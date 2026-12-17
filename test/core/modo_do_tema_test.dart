import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/core/theme/modo_do_tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sem escolha guardada, segue o celular', () async {
    SharedPreferences.setMockInitialValues({});
    final tema = ModoDoTema();
    await tema.carregar();
    expect(tema.modo, ThemeMode.system);
  });

  test('o botão troca para o contrário do que está na tela e guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final tema = ModoDoTema();
    await tema.carregar();

    await tema.alternar(Brightness.light);
    expect(tema.modo, ThemeMode.dark);

    // Na próxima abertura, volta escuro.
    final reaberto = ModoDoTema();
    await reaberto.carregar();
    expect(reaberto.modo, ThemeMode.dark);

    await reaberto.alternar(Brightness.dark);
    expect(reaberto.modo, ThemeMode.light);
    final deNovo = ModoDoTema();
    await deNovo.carregar();
    expect(deNovo.modo, ThemeMode.light);
  });

  test('avisa quem escuta quando o modo muda', () async {
    SharedPreferences.setMockInitialValues({});
    final tema = ModoDoTema();
    var avisos = 0;
    tema.addListener(() => avisos++);
    await tema.alternar(Brightness.light);
    await tema.alternar(Brightness.light);
    expect(avisos, 1);
  });
}
