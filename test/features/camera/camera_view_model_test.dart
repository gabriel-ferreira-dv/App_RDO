import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:namer_app/core/localizacao_service.dart';
import 'package:namer_app/features/camera/data/datasources/gravacao_da_foto.dart';
import 'package:namer_app/features/camera/presentation/viewmodels/camera_view_model.dart';

final _posicao =
    PosicaoGps(const LatLng(-19.9, -40.4), 5, DateTime(2026, 7, 15));
final _minimapa = Uint8List.fromList([1, 2, 3]);

class _Camera {
  final medidas = <String>[];
  final aquecidas = <List<int>>[];
  final gravadas = <FotoTirada>[];
  Future<String> Function(FotoTirada foto) gravar = (foto) async => 'final.jpg';

  CameraViewModel criar() => CameraViewModel(
        localizacao: () async => _posicao,
        medir: (caminho) async {
          medidas.add(caminho);
          return [4000, 3000];
        },
        aquecer: (dimensoes) async => aquecidas.add(dimensoes),
        gravar: (foto) {
          gravadas.add(foto);
          return gravar(foto);
        },
        centroDoMiniMapa: () => const LatLng(-19.9, -40.4),
      );
}

void main() {
  late _Camera camera;

  setUp(() => camera = _Camera());

  test('libera a próxima foto enquanto a anterior grava', () async {
    final gravando = Completer<String>();
    camera.gravar = (_) => gravando.future;
    final vm = camera.criar();

    await vm.fotografar(
      capturar: () async => 'bruta.jpg',
      capturarMiniMapa: (dimensoes) async => _minimapa,
    );
    expect(vm.processando, isFalse);
    expect(vm.processandoEmFundo, 1);
    expect(vm.fotos, isEmpty);

    gravando.complete('final.jpg');
    await pumpEventQueue();
    expect(vm.processandoEmFundo, 0);
    expect(vm.fotos, ['final.jpg']);
    expect(vm.ultimaFoto, 'final.jpg');
  });

  test('a foto leva GPS, minimapa e as medidas lidas uma vez', () async {
    List<int>? medidasDoMiniMapa;
    final vm = camera.criar();
    await vm.fotografar(
      capturar: () async => 'bruta.jpg',
      capturarMiniMapa: (dimensoes) async {
        medidasDoMiniMapa = await dimensoes;
        return _minimapa;
      },
    );
    await pumpEventQueue();

    final foto = camera.gravadas.single;
    expect(foto.caminho, 'bruta.jpg');
    expect(foto.posicao, same(_posicao));
    expect(foto.minimapa, same(_minimapa));
    expect(foto.dimensoes, [4000, 3000]);
    expect(camera.medidas, ['bruta.jpg']);
    expect(camera.aquecidas, [
      [4000, 3000]
    ]);
    expect(medidasDoMiniMapa, [4000, 3000]);
  });

  test('falha da câmera não trava o botão', () async {
    final vm = camera.criar();
    await vm.fotografar(
      capturar: () async => throw Exception('sem câmera'),
      capturarMiniMapa: (dimensoes) async => null,
    );
    expect(vm.processando, isFalse);
    expect(vm.processandoEmFundo, 0);
    expect(camera.gravadas, isEmpty);
  });

  test('falha ao gravar sai do contador sem entrar nas fotos', () async {
    camera.gravar = (_) async => throw Exception('disco cheio');
    final vm = camera.criar();
    await vm.fotografar(
      capturar: () async => 'bruta.jpg',
      capturarMiniMapa: (dimensoes) async => null,
    );
    await pumpEventQueue();
    expect(vm.processandoEmFundo, 0);
    expect(vm.fotos, isEmpty);
  });
}
