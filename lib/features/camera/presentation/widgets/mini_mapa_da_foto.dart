import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';

import '../../../mapa/presentation/widgets/mini_mapa.dart';

// O minimapa que vai no carimbo: desenhado fora da tela e capturado como
// imagem a cada foto.
class MiniMapaDaFoto {
  final _chave = GlobalKey();

  // Depois da 1ª foto os tiles já estão carregados: não espera de novo.
  bool _jaCarregouUmaVez = false;

  // Fora da tela: é capturado, mas nunca aparece.
  Widget foraDaTela(LatLng centro) => Positioned(
        left: -300,
        top: -300,
        child: SizedBox(
          width: 256,
          height: 256,
          child: RepaintBoundary(
            key: _chave,
            child: criarWidgetMiniMapa(centro),
          ),
        ),
      );

  Future<Uint8List?> capturar(Future<List<int>> dimsFuture) async {
    final sw = Stopwatch()..start();
    try {
      // Tiles já no cache: espera só alguns frames para desenhar.
      final espera = _jaCarregouUmaVez
          ? const Duration(milliseconds: 50)
          : const Duration(milliseconds: 250);
      // Em paralelo com a espera dos tiles.
      final esperaResultados = await Future.wait([
        Future.delayed(espera),
        dimsFuture,
      ]);
      final dims = esperaResultados[1] as List<int>;
      _jaCarregouUmaVez = true;
      debugPrint(
          '[timing] minimap: espera tiles+dims = ${sw.elapsedMilliseconds}ms');
      sw.reset();
      final boundary =
          _chave.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final pixelRatio = _pixelRatioPara(dims);
      final ui.Image img = await boundary.toImage(pixelRatio: pixelRatio);
      debugPrint(
          '[timing] minimap: toImage (pixelRatio=${pixelRatio.toStringAsFixed(1)}) = ${sw.elapsedMilliseconds}ms');
      sw.reset();
      final ByteData? bytes =
          await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      debugPrint(
          '[timing] minimap: toByteData(png) = ${sw.elapsedMilliseconds}ms');
      return bytes?.buffer.asUint8List();
    } catch (e) {
      debugPrint('[minimap] captura falhou: $e');
      return null;
    }
  }

  // pixelRatio mínimo para o minimapa não sair borrado na foto (25% de folga).
  double _pixelRatioPara(List<int> dims) {
    final menor = dims[0] < dims[1] ? dims[0] : dims[1];
    // 0.36 = mesma fração usada pro mapaSize em camera_service.dart.
    final targetPx = menor * 0.36;
    return ((targetPx / 256) * 1.25).clamp(3.0, 10.0);
  }
}
