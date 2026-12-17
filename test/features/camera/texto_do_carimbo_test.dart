import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/features/camera/data/datasources/texto_do_carimbo.dart';

// Onde o texto encosta e quantos pixels são letra (branco) e contorno (preto).
({int direita, int brancos, int pretos}) _medir(TextoDoCarimbo t) {
  var direita = -1, brancos = 0, pretos = 0;
  for (var y = 0; y < t.altura; y++) {
    for (var x = 0; x < t.largura; x++) {
      final i = (y * t.largura + x) * 4;
      final r = t.rgba[i], g = t.rgba[i + 1], b = t.rgba[i + 2], a = t.rgba[i + 3];
      if (a == 0) continue;
      if (x > direita) direita = x;
      if (a > 200 && r > 200 && g > 200 && b > 200) brancos++;
      if (a > 200 && r < 50 && g < 50 && b < 50) pretos++;
    }
  }
  return (direita: direita, brancos: brancos, pretos: pretos);
}

// O texto do carimbo nunca pode passar da largura útil da foto (o espaço até
// o meio e sem cobrir o minimapa): foi o que já fez o texto vazar da imagem.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Caso real da foto que estourou: serviço + passo somam ~80 caracteres.
  const servicoLongo = 'TRANSPORTE DE MATERIAIS ESCAVADOS OU SOLOS - '
      'Carga do material com carregadeira';
  final medidas = MedidasDoCarimbo.da(1920, 1080, comMinimapa: true);

  test('linha longa quebra e o bloco não passa da largura do texto', () async {
    final t = await desenharTextoDoCarimbo([servicoLongo], medidas);
    expect(t.linhas, greaterThan(1));
    expect(t.largura, medidas.larguraDoTexto + t.folga * 2);
    expect(t.rgba.length, t.largura * t.altura * 4);
  });

  test('texto curto fica numa linha só', () async {
    final t = await desenharTextoDoCarimbo(['KM 225 - Via 02 Norte'], medidas);
    expect(t.linhas, 1);
  });

  test('cada item do carimbo começa numa linha', () async {
    final t = await desenharTextoDoCarimbo(['C1', 'KM 225', 'Est. 1115'], medidas);
    expect(t.linhas, 3);
  });

  test('palavra gigante, sem espaço, também quebra em vez de vazar', () async {
    final t = await desenharTextoDoCarimbo(['A' * 200], medidas);
    expect(t.linhas, greaterThan(1));
  });

  test('letra branca com contorno preto, encostada na direita', () async {
    final t = await desenharTextoDoCarimbo(
        ['KM 225 - Via 02 Norte', 'Est. 1115 - 1120'], medidas);
    final m = _medir(t);
    expect(m.brancos, greaterThan(0));
    expect(m.pretos, greaterThan(0));
    expect(m.direita, lessThan(t.largura));
    expect(m.direita, greaterThan(t.largura - t.folga * 3));
  });

  test('acento e símbolo fora do Latin-1 não quebram o desenho', () async {
    final t = await desenharTextoDoCarimbo(
        ['Descrição: tubo Ø 600 – 2º trecho × 3'], medidas);
    expect(_medir(t).brancos, greaterThan(0));
  });

  test('foto de 12 MP: a letra sai no tamanho dela, sem ampliar', () async {
    final grande = MedidasDoCarimbo.da(4000, 3000, comMinimapa: true);
    expect(grande.fonte, closeTo(120, 0.01));
    final t = await desenharTextoDoCarimbo(['C1'], grande);
    // Uma linha tem 1,25 × a altura da letra.
    expect(t.altura - t.folga * 2, closeTo(150, 2));
  });
}
