import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ModoDoTema extends ChangeNotifier {
  static const _chave = 'modo_do_tema';

  ThemeMode _modo = ThemeMode.system;
  ThemeMode get modo => _modo;

  void _mudar(ThemeMode novo) {
    if (novo == _modo) return;
    _modo = novo;
    notifyListeners();
  }

  Future<void> carregar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _mudar(switch (prefs.getString(_chave)) {
        'claro' => ThemeMode.light,
        'escuro' => ThemeMode.dark,
        _ => ThemeMode.system,
      });
    } catch (e) {
      debugPrint("Modo do tema: falha ao ler do aparelho: $e");
    }
  }

  Future<void> alternar(Brightness naTela) async {
    final paraEscuro = naTela == Brightness.light;
    _mudar(paraEscuro ? ThemeMode.dark : ThemeMode.light);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_chave, paraEscuro ? 'escuro' : 'claro');
    } catch (e) {
      debugPrint('Modo do tema: falha ao guardar: $e');
    }
  }
}
