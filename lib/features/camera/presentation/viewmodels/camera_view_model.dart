import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../../../core/localizacao_service.dart';
import '../../data/datasources/gravacao_da_foto.dart';

// As fotos desta abertura da câmera. Tirar a foto e desenhar o minimapa são
// da tela, que tem o preview; carimbar e gravar seguem daqui, em segundo
// plano, mesmo que a tela feche.
class CameraViewModel extends ChangeNotifier with DescarteSeguro {
  CameraViewModel({
    required Future<PosicaoGps> Function() localizacao,
    required Future<List<int>> Function(String caminho) medir,
    required Future<void> Function(List<int> dimensoes) aquecer,
    required Future<String> Function(FotoTirada foto) gravar,
    required LatLng Function() centroDoMiniMapa,
  })  : _localizacao = localizacao,
        _medir = medir,
        _aquecer = aquecer,
        _gravar = gravar,
        _centroDoMiniMapa = centroDoMiniMapa;

  final Future<PosicaoGps> Function() _localizacao;
  final Future<List<int>> Function(String caminho) _medir;
  final Future<void> Function(List<int> dimensoes) _aquecer;
  final Future<String> Function(FotoTirada foto) _gravar;
  final LatLng Function() _centroDoMiniMapa;

  final List<String> _fotos = [];
  bool _processando = false;
  // Fotos cujo carimbo/gravação ainda estão rodando na fila do isolate.
  int _processandoEmFundo = 0;

  // Viva: a galeria aberta recebe as fotos que terminarem depois.
  List<String> get fotos => UnmodifiableListView(_fotos);
  String? get ultimaFoto => _fotos.isEmpty ? null : _fotos.last;
  bool get processando => _processando;
  int get processandoEmFundo => _processandoEmFundo;
  LatLng get centroDoMiniMapa => _centroDoMiniMapa();

  // [capturar] tira a foto e devolve o arquivo; [capturarMiniMapa] desenha o
  // minimapa com as medidas da foto.
  Future<void> fotografar({
    required Future<String> Function() capturar,
    required Future<Uint8List?> Function(Future<List<int>> dimensoes)
        capturarMiniMapa,
  }) async {
    final sw = Stopwatch()..start();
    try {
      mudar(() => _processando = true);
      final caminho = await capturar();
      final momento = DateTime.now();
      debugPrint('[timing] takePicture = ${sw.elapsedMilliseconds}ms');
      sw.reset();
      // Lida uma vez só: serve ao minimapa e ao processarFoto.
      final dimsFuture = _medir(caminho);
      // Prepara logo e fonte no isolate, em paralelo com GPS e minimapa.
      unawaited(dimsFuture.then(_aquecer));
      // GPS e minimapa em paralelo.
      final resultados = await Future.wait([
        _localizacao(),
        capturarMiniMapa(dimsFuture),
      ]);
      final foto = FotoTirada(
        caminho: caminho,
        posicao: resultados[0] as PosicaoGps,
        minimapa: resultados[1] as Uint8List?,
        dimensoes: await dimsFuture,
        momento: momento,
      );
      debugPrint(
          '[timing] localizacao+minimap (paralelo) = ${sw.elapsedMilliseconds}ms');

      // O resto roda em segundo plano, na ordem; a câmera já libera para a
      // próxima foto.
      mudar(() => _processandoEmFundo++);
      unawaited(_gravarEmFundo(foto));
    } catch (e) {
      debugPrint('Erro ao tirar foto: $e');
    } finally {
      mudar(() => _processando = false);
    }
  }

  Future<void> _gravarEmFundo(FotoTirada foto) async {
    final sw = Stopwatch()..start();
    try {
      final caminho = await _gravar(foto);
      debugPrint(
          '[timing] foto finalizada em fundo = ${sw.elapsedMilliseconds}ms');
      mudar(() => _fotos.add(caminho));
    } catch (e) {
      debugPrint('Falha ao finalizar foto em segundo plano: $e');
    } finally {
      mudar(() => _processandoEmFundo--);
    }
  }
}
