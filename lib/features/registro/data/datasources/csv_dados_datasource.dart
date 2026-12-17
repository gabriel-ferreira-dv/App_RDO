import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';
import '../../../../core/dados_remotos.dart';

// SevNotaveis.csv — uma linha por passo de serviço, com as colunas:
//   Atividade;Servico notavel;SERVIÇO CORRELATO (PASSO);Trecho
const String caminhoCSVdados = 'assets/SevNotaveis.csv';
const String caminhoCSVkm = 'assets/KMxEst.csv';
const String caminhoCSVestacasCoords = 'assets/estacas_coords.csv';
const String caminhoSerN = caminhoCSVdados;

// Índices das colunas de SevNotaveis.csv.
const int colAtividade = 0;
const int colServicoNotavel = 1;
const int colPasso = 2;
const int colTrecho = 3;

// Lê o CSV em UTF-8 e, se falhar, em Latin-1 (o Excel pt-BR salva em
// Windows-1252).
@visibleForTesting
String decodificarCsv(List<int> bytes) {
  try {
    return utf8
        .decode(bytes); // rejeita bytes inválidos (allowMalformed: false)
  } on FormatException {
    return latin1.decode(bytes);
  }
}

// As planilhas da obra: a cópia baixada do servidor ou, sem ela, a do APK.
class PlanilhasDaObra {
  const PlanilhasDaObra(this._dados);

  final DadosRemotos _dados;

  Future<String> _conteudo(String assetPath) async {
    final remoto = _dados.arquivo(assetPath.split('/').last);
    if (remoto != null) return decodificarCsv(await remoto.readAsBytes());
    final dados = await rootBundle.load(assetPath);
    return decodificarCsv(dados.buffer.asUint8List());
  }

  Future<List<List<dynamic>>> ler(String caminho) async {
    try {
      final rawData = await _conteudo(caminho);
      final dados = Csv().decode(rawData);
      return dados.isEmpty ? [] : dados.skip(1).toList();
    } catch (e) {
      print('Erro ao ler CSV: $e');
      return [];
    }
  }

  // Valores distintos e ordenados de [alvo], nas linhas que casam com
  // [filtros].
  Future<List<String>> valoresDistintos(
    String caminho,
    int alvo,
    Map<int, String> filtros,
  ) async {
    final dados = await ler(caminho);
    final valores = dados
        .where((linha) =>
            linha.length > alvo &&
            filtros.entries.every((f) =>
                linha.length > f.key &&
                linha[f.key].toString().trim() == f.value.trim()))
        .map((linha) => linha[alvo].toString().trim())
        .where((v) => v.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return valores;
  }
}
