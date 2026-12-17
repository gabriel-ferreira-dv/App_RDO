import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:namer_app/core/utils/arquivos_da_foto.dart';
import 'package:namer_app/features/camera/data/datasources/carimbo_service.dart';

// Pixels quase brancos (texto do carimbo) no quarto inferior direito.
int _pixelsBrancosEmbaixoADireita(img.Image foto) {
  var brancos = 0;
  for (var y = foto.height ~/ 2; y < foto.height; y++) {
    for (var x = foto.width ~/ 2; x < foto.width; x++) {
      final px = foto.getPixel(x, y);
      if (px.r > 200 && px.g > 200 && px.b > 200) brancos++;
    }
  }
  return brancos;
}

void main() {
  late Directory pasta;

  setUp(() => pasta = Directory.systemTemp.createTempSync('foto_sem_carimbo'));
  tearDown(() => pasta.deleteSync(recursive: true));

  test('com destino, a carimbada vai para outro arquivo e a original fica intacta',
      () {
    final lisa = img.Image(width: 640, height: 360);
    img.fill(lisa, color: img.ColorRgb8(90, 120, 90));
    final original = File('${pasta.path}/foto.jpg')
      ..writeAsBytesSync(img.encodeJpg(lisa));
    final bytesDaOriginal = original.readAsBytesSync();
    final destino = '${pasta.path}/carimbada.jpg';

    // Bloco branco no lugar do texto: o desenho dele tem teste próprio
    // (texto_do_carimbo_test.dart).
    const largura = 120, altura = 40;
    editarImagemParaTeste(EditarParams(
      original.path,
      File('assets/logo.png').readAsBytesSync(),
      texto: TransferableTypedData.fromList(
          [Uint8List(largura * altura * 4)..fillRange(0, largura * altura * 4, 255)]),
      textoLargura: largura,
      textoAltura: altura,
      textoFolga: 0,
      destino: destino,
    ));

    expect(original.readAsBytesSync(), bytesDaOriginal);
    final carimbada = img.decodeJpg(File(destino).readAsBytesSync())!;
    expect([carimbada.width, carimbada.height], [640, 360]);
    expect(_pixelsBrancosEmbaixoADireita(img.decodeJpg(bytesDaOriginal)!), 0);
    expect(_pixelsBrancosEmbaixoADireita(carimbada), greaterThan(0));

    // O texto encosta no canto inferior direito, a uma margem das bordas.
    final margem = MedidasDoCarimbo.da(640, 360, comMinimapa: false).margem;
    final dentro = carimbada.getPixel(640 - margem - 3, 360 - margem - 3);
    final fora = carimbada.getPixel(640 - margem + 2, 360 - margem + 2);
    expect(dentro.r, greaterThan(200));
    expect(fora.r, lessThan(160));
  });

  test('a letra do carimbo acompanha a resolução da foto', () {
    expect(MedidasDoCarimbo.da(1920, 1080, comMinimapa: false).fonte,
        closeTo(43.2, 0.01));
    expect(MedidasDoCarimbo.da(1080, 1920, comMinimapa: false).fonte,
        closeTo(43.2, 0.01));
    expect(MedidasDoCarimbo.da(4000, 3000, comMinimapa: false).fonte,
        closeTo(120, 0.01));
    expect(File('assets/fonts/roboto_bold.ttf').existsSync(), isTrue);
  });

  test('o texto vai no máximo até o meio da foto e não cobre o minimapa', () {
    for (final (w, h) in [(1920, 1080), (1080, 1920), (4000, 3000), (640, 360)]) {
      for (final comMinimapa in [false, true]) {
        final m = MedidasDoCarimbo.da(w, h, comMinimapa: comMinimapa);
        final direita = w - m.margem;
        expect(m.larguraDoTexto, lessThanOrEqualTo(direita - (w / 2).round()));
        if (comMinimapa) {
          expect(direita - m.larguraDoTexto,
              greaterThanOrEqualTo(m.margem + m.moldura),
              reason: '$w x $h: texto em cima do minimapa');
        }
      }
    }
  });

  test('foto com EXIF de girada troca largura e altura', () {
    final girada = img.Image(width: 64, height: 32)..exif.imageIfd.orientation = 6;
    expect(dimensoesEmPe(img.encodeJpg(girada), [64, 32]), [32, 64]);
    expect(dimensoesEmPe(img.encodeJpg(img.Image(width: 64, height: 32)), [64, 32]),
        [64, 32]);
    expect(dimensoesEmPe(null, [64, 32]), [64, 32]);
  });

  test('a hora do carimbo sai no formato de sempre', () {
    expect(dataHoraDoCarimbo(DateTime(2026, 9, 4, 7, 5)), '04/09/2026 07:05');
  });

  test('a original e o minimapa ficam em pastas próprias, com o mesmo nome', () {
    final arquivos = ArquivosDaFoto.dentroDe(pasta.path, 'CAP123.jpg');
    expect(arquivos.carimbada, endsWith('CAP123.jpg'));
    expect(arquivos.original, contains('originais'));
    expect(arquivos.minimapa, endsWith('CAP123.png'));
    expect(Directory('${pasta.path}/originais').existsSync(), isTrue);
    expect(Directory('${pasta.path}/minimapas').existsSync(), isTrue);
  });

  test('foto antiga, sem a original guardada, não tem versão sem carimbo', () {
    final arquivos = ArquivosDaFoto.dentroDe(pasta.path, 'CAP123.jpg');
    File(arquivos.carimbada).writeAsBytesSync([1]);
    expect(originalDaFoto(arquivos.carimbada), isNull);

    File(arquivos.original).writeAsBytesSync([1]);
    expect(originalDaFoto(arquivos.carimbada), arquivos.original);
  });
}
