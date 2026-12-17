import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

// Texto do carimbo desenhado pelo próprio Flutter, com a Roboto Bold, já no
// tamanho da foto: sai nítido em qualquer resolução e com qualquer caractere.
// Antes eram fontes bitmap em vários tamanhos, e a maior (44 px) era ampliada
// nas fotos de 12 MP, o que borrava o texto.
//
// O desenho precisa do motor do Flutter, então roda no isolate principal. O
// isolate do carimbo (carimbo_service.dart) só cola o bloco pronto na foto.

// Altura da letra em relação ao menor lado da foto.
const double fracaoDoTextoNaFoto = 0.040;

// Medidas do carimbo numa foto. Contas puras: valem também no isolate.
class MedidasDoCarimbo {
  // Altura da letra, em pixels da foto.
  final double fonte;

  // Distância das bordas da foto até o logo, o texto e o minimapa.
  final int margem;

  // Lado do minimapa e as duas bordas da moldura dele.
  final int mapa;
  final int bordaPreta;
  final int bordaBranca;

  // Linha mais longa do texto: até o meio da foto, sem passar do minimapa.
  final int larguraDoTexto;

  const MedidasDoCarimbo._({
    required this.fonte,
    required this.margem,
    required this.mapa,
    required this.bordaPreta,
    required this.bordaBranca,
    required this.larguraDoTexto,
  });

  int get moldura => mapa + (bordaPreta + bordaBranca) * 2;

  factory MedidasDoCarimbo.da(int largura, int altura,
      {required bool comMinimapa}) {
    final menor = min(largura, altura);
    final margem = (menor * 0.015).round();
    final fonte = menor * fracaoDoTextoNaFoto;
    final mapa = (menor * 0.36).round();
    final bordaPreta = (mapa * 0.01).round().clamp(1, 6);
    final bordaBranca = (mapa * 0.015).round().clamp(2, 10);
    final moldura = mapa + (bordaPreta + bordaBranca) * 2;

    final direita = largura - margem;
    final minimapaAte = comMinimapa ? margem + moldura : 0;
    final larguraDoTexto = min(
      direita - (largura / 2).round(),
      direita - minimapaAte - margem,
    ).clamp((fonte * 4).round(), largura);

    return MedidasDoCarimbo._(
      fonte: fonte,
      margem: margem,
      mapa: mapa,
      bordaPreta: bordaPreta,
      bordaBranca: bordaBranca,
      larguraDoTexto: larguraDoTexto,
    );
  }
}

// Texto pronto pra colar na foto: pixels RGBA sem pré-multiplicar. As linhas
// ficam alinhadas à direita, a [folga] pixels da borda direita e da de baixo
// (o contorno passa um pouco da letra).
class TextoDoCarimbo {
  final Uint8List rgba;
  final int largura;
  final int altura;
  final int folga;
  final int linhas;

  const TextoDoCarimbo({
    required this.rgba,
    required this.largura,
    required this.altura,
    required this.folga,
    required this.linhas,
  });
}

// O motor não desenhou o texto (por exemplo, com o app em segundo plano). A
// foto não é carimbada agora: quem chamou tenta de novo depois.
class CarimboIndisponivel implements Exception {
  final Object causa;
  const CarimboIndisponivel(this.causa);

  @override
  String toString() => 'Texto do carimbo não foi desenhado: $causa';
}

const String _familia = 'CarimboRDO';
const Duration _limite = Duration(seconds: 15);

Future<void>? _fonteCarregada;

// Registra a Roboto no motor uma vez só. Se falhar, tenta de novo na próxima.
Future<void> carregarFonteDoCarimbo() async {
  final carregando = _fonteCarregada ??= _carregarFonte();
  try {
    await carregando;
  } catch (_) {
    _fonteCarregada = null;
    rethrow;
  }
}

Future<void> _carregarFonte() async {
  final dados = await rootBundle.load('assets/fonts/roboto_bold.ttf');
  await ui.loadFontFromList(dados.buffer.asUint8List(), fontFamily: _familia);
}

// Desenha as linhas do carimbo, letra branca com contorno preto, quebrando
// as longas na largura das [medidas].
Future<TextoDoCarimbo> desenharTextoDoCarimbo(
    List<String> blocos, MedidasDoCarimbo medidas) async {
  try {
    await carregarFonteDoCarimbo();

    // Contorno preto em volta da letra: lê em fundo claro ou escuro.
    final contorno = max(2.0, medidas.fonte * 0.12);
    final folga = contorno.ceil() + 1;

    ui.Paragraph paragrafo(ui.Paint tinta) {
      final construtor = ui.ParagraphBuilder(ui.ParagraphStyle(
        textAlign: ui.TextAlign.right,
        fontFamily: _familia,
        fontSize: medidas.fonte,
        height: 1.25,
      ))
        ..pushStyle(ui.TextStyle(
          fontFamily: _familia,
          fontSize: medidas.fonte,
          height: 1.25,
          foreground: tinta,
        ))
        ..addText(blocos.join('\n'));
      return construtor.build()
        ..layout(ui.ParagraphConstraints(
            width: medidas.larguraDoTexto.toDouble()));
    }

    // O contorno não muda a medida das letras: os dois quebram igual.
    final borda = paragrafo(ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = contorno
      ..strokeJoin = ui.StrokeJoin.round
      ..color = const ui.Color(0xFF000000));
    final letra = paragrafo(ui.Paint()..color = const ui.Color(0xFFFFFFFF));

    final largura = medidas.larguraDoTexto + folga * 2;
    final altura = letra.height.ceil() + folga * 2;
    final origem = ui.Offset(folga.toDouble(), folga.toDouble());

    final gravador = ui.PictureRecorder();
    ui.Canvas(gravador)
      ..drawParagraph(borda, origem)
      ..drawParagraph(letra, origem);
    final desenho = gravador.endRecording();
    final imagem = await desenho.toImage(largura, altura).timeout(_limite);
    desenho.dispose();
    try {
      final dados = await imagem
          .toByteData(format: ui.ImageByteFormat.rawStraightRgba)
          .timeout(_limite);
      if (dados == null) throw StateError('imagem sem pixels');
      return TextoDoCarimbo(
        rgba: dados.buffer.asUint8List(dados.offsetInBytes, dados.lengthInBytes),
        largura: largura,
        altura: altura,
        folga: folga,
        linhas: letra.computeLineMetrics().length,
      );
    } finally {
      imagem.dispose();
    }
  } on CarimboIndisponivel {
    rethrow;
  } catch (e) {
    throw CarimboIndisponivel(e);
  }
}
