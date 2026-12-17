import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Os serviços chegam pelo construtor ou pelo Provider: nada de singleton
// (.instancia) nem do antigo Dependencias estático.
void main() {
  test('lib/ sem .instancia e sem Dependencias.', () {
    final proibido = RegExp(r'\.instancia\b|\bDependencias\.');
    final achados = <String>[];
    final arquivos = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final arquivo in arquivos) {
      final linhas = arquivo.readAsLinesSync();
      for (var i = 0; i < linhas.length; i++) {
        if (proibido.hasMatch(linhas[i])) {
          achados.add('${arquivo.path}:${i + 1}: ${linhas[i].trim()}');
        }
      }
    }
    expect(achados, isEmpty, reason: achados.join('\n'));
  });
}
