import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;

import '../../../../core/localizacao_service.dart';
import '../../../../core/extensions/data_hora_extensions.dart';
import 'texto_do_carimbo.dart';

export 'texto_do_carimbo.dart'
    show CarimboIndisponivel, MedidasDoCarimbo, fracaoDoTextoNaFoto;



// Posição do carimbo: a mesma filtrada do mapa (ver LocalizacaoService).
Future<PosicaoGps> pegarLocalizacao(LocalizacaoService localizacao) async {
  bool ativo = await Geolocator.isLocationServiceEnabled();
  if (!ativo) throw Exception('Serviço de localização desativado');

  LocationPermission permissao = await Geolocator.checkPermission();
  if (permissao == LocationPermission.denied) {
    permissao = await Geolocator.requestPermission();
    if (permissao == LocationPermission.denied) throw Exception('Permissão negada');
  }

  final posicao = await localizacao.posicaoConfiavel();
  if (posicao == null) throw Exception('Não foi possível obter a localização');
  return posicao;
}



// Textos do carimbo em ordem de leitura. Campo vazio não vira linha: a foto
// de paralisação pode não ter KM, e a descrição é opcional.
List<String> blocosDoCarimbo({
  required String trecho,
  required String kmtrecho,
  required String via,
  required String estacaInicial,
  required String estacaFinal,
  required String servNotavel,
  required String servNotavelDetalhe,
  required String descricao,
  required String dataHora,
  required double lat,
  required double lon,
}) {
  final km = kmtrecho.trim();
  final sentido = via.trim();
  return [
    trecho,
    // Sem via, sem o traço.
    if (km.isNotEmpty) sentido.isEmpty ? 'KM $km' : 'KM $km - $sentido'
    else if (sentido.isNotEmpty) sentido,
    // Área de apoio não tem estaca.
    if (estacaInicial.isNotEmpty) 'Est. $estacaInicial - $estacaFinal',
    servNotavel,
    servNotavelDetalhe,
    if (descricao.trim().isNotEmpty) 'Descrição: ${descricao.trim()}',
    dataHora,
    'Lat: ${lat.toStringAsFixed(4)} Lon: ${lon.toStringAsFixed(4)}',
  ].where((b) => b.trim().isNotEmpty).toList();
}

// Data e hora como saem no carimbo ("24/09/2026 13:10"), no horário local.
String dataHoraDoCarimbo(DateTime momento) {
  final m = momento.toLocal();
  return '${m.dataCurta} ${m.horaCurta}';
}

class EditarParams {
  final String imagePath;
  final Uint8List logoBytes;

  // Texto pronto (ver texto_do_carimbo.dart), colado no canto inferior
  // direito: [textoFolga] é a sobra em volta das letras.
  final TransferableTypedData texto;
  final int textoLargura;
  final int textoAltura;
  final int textoFolga;

  final Uint8List? minimapBytes;

  final TransferableTypedData? fotoRaw;
  final int? fotoW;
  final int? fotoH;

  // Onde gravar a foto carimbada; null = por cima de [imagePath].
  final String? destino;

  EditarParams(
    this.imagePath,
    this.logoBytes, {
    required this.texto,
    required this.textoLargura,
    required this.textoAltura,
    required this.textoFolga,
    this.minimapBytes,
    this.fotoRaw,
    this.fotoW,
    this.fotoH,
    this.destino,
  });
}


img.Image? _logoCache;

final Map<int, img.Image> _logoResizedCache = {};

// Carimbo completo fora do isolate, para teste.
@visibleForTesting
void editarImagemParaTeste(EditarParams params) => _editarImagem(params);

void _editarImagem(EditarParams p) {
  final sw = Stopwatch()..start();
  img.Image foto;
  if (p.fotoRaw != null) {

    final bytes = p.fotoRaw!.materialize().asUint8List();
    foto = img.Image.fromBytes(
      width: p.fotoW!,
      height: p.fotoH!,
      bytes: bytes.buffer,
      numChannels: 4,
      order: img.ChannelOrder.rgba,
    );
    debugPrint('[timing] isolate: foto de raw nativo (${foto.width}x${foto.height}) = ${sw.elapsedMilliseconds}ms');
  } else {
    foto = img.decodeImage(File(p.imagePath).readAsBytesSync())!;
    debugPrint('[timing] isolate: decode foto (${foto.width}x${foto.height}) = ${sw.elapsedMilliseconds}ms');
    sw.reset();

    foto = img.bakeOrientation(foto);
    debugPrint('[timing] isolate: bakeOrientation = ${sw.elapsedMilliseconds}ms');
  }
  sw.reset();

  final W = foto.width;
  final H = foto.height;
  final medidas =
      MedidasDoCarimbo.da(W, H, comMinimapa: p.minimapBytes != null);
  final margem = medidas.margem;
  final branco = img.ColorRgb8(255, 255, 255);


  final logoLargFull = (W * 0.20).round();
  final logoOrig = _logoCache ??= img.decodeImage(p.logoBytes)!;
  final logoFull = _logoResizedCache[logoLargFull] ??= img.copyResize(logoOrig,
      width: logoLargFull, interpolation: img.Interpolation.average);
  img.compositeImage(foto, logoFull, dstX: margem, dstY: margem);
  debugPrint('[timing] isolate: logo = ${sw.elapsedMilliseconds}ms');
  sw.reset();

  // Texto no canto inferior direito, já no tamanho da foto: só colar.
  final texto = img.Image.fromBytes(
    width: p.textoLargura,
    height: p.textoAltura,
    bytes: p.texto.materialize(),
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  img.compositeImage(foto, texto,
      dstX: max(0, W - margem - (p.textoLargura - p.textoFolga)),
      dstY: max(0, H - margem - (p.textoAltura - p.textoFolga)));
  debugPrint('[timing] isolate: texto = ${sw.elapsedMilliseconds}ms');
  sw.reset();

  // Minimapa no canto inferior esquerdo.
  if (p.minimapBytes != null) {
    final miniImg = img.decodePng(p.minimapBytes!);
    if (miniImg != null) {
      final mapa = img.copyResize(miniImg,
          width: medidas.mapa, height: medidas.mapa,
          interpolation: img.Interpolation.average);
      // Borda preta e branca: visível em fundo claro ou escuro.
      final bordaPreta = medidas.bordaPreta;
      final bordaBranca = medidas.bordaBranca;
      final frameSize = medidas.moldura;
      final frame     = img.Image(width: frameSize, height: frameSize);
      img.fill(frame, color: img.ColorRgb8(0, 0, 0));
      img.fillRect(frame,
          x1: bordaPreta, y1: bordaPreta,
          x2: frameSize - bordaPreta, y2: frameSize - bordaPreta,
          color: branco);
      img.compositeImage(frame, mapa, dstX: bordaPreta + bordaBranca, dstY: bordaPreta + bordaBranca);
      img.compositeImage(foto, frame,
          dstX: margem, dstY: H - margem - frameSize);
    }
  }
  debugPrint('[timing] isolate: minimap composite = ${sw.elapsedMilliseconds}ms');
  sw.reset();


  File(p.destino ?? p.imagePath).writeAsBytesSync(
      img.encodeJpg(foto, quality: 85, chroma: img.JpegChroma.yuv420));
  debugPrint('[timing] isolate: encodeJpg+write = ${sw.elapsedMilliseconds}ms');
}

class _AquecerParams {
  final int fotoWidth;
  final Uint8List logoBytes;

  _AquecerParams(this.fotoWidth, this.logoBytes);
}

void _aquecerCaches(_AquecerParams p) {
  final logoOrig = _logoCache ??= img.decodeImage(p.logoBytes)!;
  final logoLarg = (p.fotoWidth * 0.20).round();
  _logoResizedCache[logoLarg] ??= img.copyResize(logoOrig,
      width: logoLarg, interpolation: img.Interpolation.average);
}


class _FotoWorker {
  static Future<_FotoWorker>? _instanciaFutura;

  final SendPort _commandPort;

  _FotoWorker._(this._commandPort);

  static Future<_FotoWorker> obter() {
    return _instanciaFutura ??= _criar();
  }

  static Future<_FotoWorker> _criar() async {
    final readyPort = ReceivePort();
    await Isolate.spawn(_workerMain, readyPort.sendPort);
    final commandPort = await readyPort.first as SendPort;
    return _FotoWorker._(commandPort);
  }

  Future<void> processar(EditarParams params) => _enviar(params);

  Future<void> aquecer(_AquecerParams params) => _enviar(params);

  Future<void> _enviar(Object params) async {
    final replyPort = ReceivePort();
    _commandPort.send([params, replyPort.sendPort]);
    final resultado = await replyPort.first;
    replyPort.close();
    if (resultado is String) {
      throw Exception(resultado);
    }
  }
}

void _workerMain(SendPort mainPort) {
  final commandPort = ReceivePort();
  mainPort.send(commandPort.sendPort);
  commandPort.listen((message) {
    final params = message[0];
    final replyPort = message[1] as SendPort;
    try {
      if (params is _AquecerParams) {
        _aquecerCaches(params);
      } else {
        _editarImagem(params as EditarParams);
      }
      replyPort.send(true);
    } catch (e) {
      replyPort.send(e.toString());
    }
  });
}


Future<void> aquecerProcessadorFoto() async {
  await Future.wait([
    _FotoWorker.obter(),
    _carregarLogo(),
    _carregarFonteSemErro(),
  ]);
}

// A fonte que falhar aqui é carregada de novo na hora da foto.
Future<void> _carregarFonteSemErro() async {
  try {
    await carregarFonteDoCarimbo();
  } catch (e) {
    debugPrint('Fonte do carimbo não carregou agora: $e');
  }
}

Future<List<int>> dimensoesImagem(String path) async {
  try {
    final raf = await File(path).open();
    final buffer = Uint8List(65536);
    final lido = await raf.readInto(buffer);
    await raf.close();
    final dados = buffer.sublist(0, lido);
    final info = img.findDecoderForData(dados)?.startDecode(dados);
    if (info != null && info.width > 0) return [info.width, info.height];
  } catch (_) {}
  return [4000, 3000]; // Padrão seguro para fotos de alta resolução.
}

// Largura e altura da foto em pé. O cabeçalho do JPEG dá o tamanho do sensor;
// com o celular deitado de lado o EXIF manda girar (orientação 5 a 8).
@visibleForTesting
List<int> dimensoesEmPe(Uint8List? jpg, List<int> dims) {
  if (jpg == null) return dims;
  try {
    final orientacao = img.decodeJpgExif(jpg)?.imageIfd.orientation ?? 1;
    if (orientacao >= 5 && orientacao <= 8) return [dims[1], dims[0]];
  } catch (_) {}
  return dims;
}

Uint8List? _logoBytesCache;

Future<Uint8List> _carregarLogo() async {
  if (_logoBytesCache != null) return _logoBytesCache!;
  final data = await rootBundle.load('assets/logo.png');
  return _logoBytesCache = data.buffer.asUint8List();
}

// Carimba a foto [imagePath]. Com [destino], a carimbada vai para outro
// arquivo e a original fica intacta (é dela que o carimbo é refeito quando o
// registro é editado). [momento] é a hora que sai no carimbo; sem ele, agora.
// Lança [CarimboIndisponivel] se o texto não pôde ser desenhado.
Future<void> processarFoto(String imagePath, double lat, double lon,
    String trecho, String kmtrecho, String estacaInicial, String estacaFinal,
    String via, String descricao, String servNotavel, String servNotavelDetalhes,
    {Uint8List? minimapBytes, List<int>? dimsConhecidas, String? destino,
    DateTime? momento}) async {
  final sw = Stopwatch()..start();
  final logoBytes = await _carregarLogo();
  final worker = await _FotoWorker.obter();
  debugPrint('[timing] logo e worker prontos = ${sw.elapsedMilliseconds}ms');
  sw.reset();

  Uint8List? bytesJpg;
  TransferableTypedData? fotoRaw;
  int? fotoW;
  int? fotoH;
  try {
    bytesJpg = await File(imagePath).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytesJpg);
    final frame = await codec.getNextFrame();
    final dados = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (dados != null) {
      fotoW = frame.image.width;
      fotoH = frame.image.height;
      fotoRaw = TransferableTypedData.fromList([dados.buffer.asUint8List()]);
    }
    frame.image.dispose();
    codec.dispose();
  } catch (e) {
    debugPrint('Decode nativo falhou (usando fallback em Dart puro): $e');
  }
  debugPrint('[timing] decode nativo (Skia) = ${sw.elapsedMilliseconds}ms');
  sw.reset();

  // O texto é desenhado para a foto já em pé, no tamanho dela.
  final dims = fotoW != null && fotoH != null
      ? [fotoW, fotoH]
      : dimensoesEmPe(bytesJpg, dimsConhecidas ?? await dimensoesImagem(imagePath));
  final medidas =
      MedidasDoCarimbo.da(dims[0], dims[1], comMinimapa: minimapBytes != null);
  final texto = await desenharTextoDoCarimbo(
    blocosDoCarimbo(
      trecho: trecho,
      kmtrecho: kmtrecho,
      via: via,
      estacaInicial: estacaInicial,
      estacaFinal: estacaFinal,
      servNotavel: servNotavel,
      servNotavelDetalhe: servNotavelDetalhes,
      descricao: descricao,
      dataHora: dataHoraDoCarimbo(momento ?? DateTime.now()),
      lat: lat,
      lon: lon,
    ),
    medidas,
  );
  debugPrint('[timing] texto do carimbo (${texto.linhas} linhas) = ${sw.elapsedMilliseconds}ms');
  sw.reset();

  await worker.processar(EditarParams(
    imagePath,
    logoBytes,
    texto: TransferableTypedData.fromList([texto.rgba]),
    textoLargura: texto.largura,
    textoAltura: texto.altura,
    textoFolga: texto.folga,
    minimapBytes: minimapBytes,
    fotoRaw: fotoRaw,
    fotoW: fotoW,
    fotoH: fotoH,
    destino: destino,
  ));
  debugPrint('[timing] processar (isolate persistente) = ${sw.elapsedMilliseconds}ms');
}


// Adianta o que dá antes da foto: a fonte no motor e o logo no isolate.
Future<void> aquecerCachesParaFoto(List<int> dims) async {
  final logoBytes = await _carregarLogo();
  final worker = await _FotoWorker.obter();
  await Future.wait([
    _carregarFonteSemErro(),
    worker.aquecer(_AquecerParams(dims[0], logoBytes)),
  ]);
}
