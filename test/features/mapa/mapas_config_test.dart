import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/core/obra/config_da_obra.dart';
import 'package:namer_app/features/mapa/domain/regras/mapas_da_obra.dart';

// A atualização remota depende de três nomes idênticos: a pasta de assets, a
// pasta baixada (dados_remotos) e a coluna `nome` do Supabase. Estes testes
// travam as duas pontas que vivem no repositório — a terceira (Supabase) é
// responsabilidade do administrador, e o app confia nela.
void main() {
  const obra = configPadrao;

  // Os tiles não são mais versionados (ver .gitignore): num clone novo a pasta
  // nem existe, e o mapa vem do Supabase. Onde ela existe — a máquina de quem
  // gera os .zip — a conferência continua valendo.
  test('todo mapa do config tem a pasta de tiles correspondente', () {
    for (final mapa in obra.mapas) {
      final dir = Directory(mapa.assetDir);
      if (!dir.existsSync()) continue;
      final webps =
          dir.listSync().where((f) => f.path.endsWith('.webp')).length;
      expect(webps, greaterThan(0),
          reason: '${mapa.assetDir} não tem tiles .webp');
    }
  });

  test('ehNomeDeMapa reconhece os mapas e recusa CSVs', () {
    for (final mapa in obra.mapas) {
      expect(obra.ehNomeDeMapa(mapa.nome), isTrue);
    }
    // Nomes de CSV não podem ser confundidos com mapa — senão a atualização
    // trataria um mapa de 100+ MB como um download automático de CSV.
    expect(obra.ehNomeDeMapa('KMxEst.csv'), isFalse);
    expect(obra.ehNomeDeMapa('SevNotaveis.csv'), isFalse);
    // O esquema antigo não deve mais casar.
    expect(obra.ehNomeDeMapa('overlay'), isFalse);
    expect(obra.ehNomeDeMapa('overlay2'), isFalse);
  });

  // Os mapas são divididos em grupos e cada usuário recebe um ou os dois (ver
  // supabase/mapas_por_usuario.sql). O que a subcontratada enxerga da obra da
  // CBM, e vice-versa, sai daqui.
  group('grupos de mapa', () {
    test('quem só tem CBM não vê o mapa da subcontratada', () {
      final nomes = obra.mapasDosGrupos({grupoCbm}).map((m) => m.nome);
      expect(nomes, contains('D2'));
      expect(nomes, isNot(contains('GEO_dreno')));
    });

    test('quem só tem SUB CONTRATADA vê apenas o mapa dela', () {
      final nomes =
          obra.mapasDosGrupos({grupoSubContratada}).map((m) => m.nome);
      expect(nomes, ['GEO_dreno']);
    });

    test('nos dois grupos vê todos os mapas', () {
      expect(obra.mapasDosGrupos({grupoCbm, grupoSubContratada}).length,
          obra.mapas.length);
    });

    test('sem grupo nenhum não sobra mapa solto', () {
      expect(obra.mapasDosGrupos({}), isEmpty);
    });

    test('grupoDoMapa responde pelo nome, com padrão seguro', () {
      expect(obra.grupoDoMapa('D2'), grupoCbm);
      expect(obra.grupoDoMapa('GEO_dreno'), grupoSubContratada);
      // Nome desconhecido cai no grupo de todo mundo, nunca no restrito.
      expect(obra.grupoDoMapa('inexistente'), grupoCbm);
    });
  });

  test('nomes de mapa são únicos', () {
    final nomes = obra.mapas.map((m) => m.nome).toList();
    expect(nomes.toSet().length, nomes.length);
  });

  test('rótulo tem fallback para nome desconhecido', () {
    expect(obra.rotuloDoMapa('C1'), 'Mapa do trecho C1');
    expect(obra.rotuloDoMapa('inexistente'), 'Mapa (inexistente)');
  });
}
