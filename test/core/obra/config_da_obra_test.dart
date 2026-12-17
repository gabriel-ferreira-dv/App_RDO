import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/core/obra/config_da_obra.dart';
import 'package:namer_app/core/obra/obra_atual.dart';
import 'package:namer_app/core/utils/utm.dart';
import 'package:namer_app/features/mapa/domain/regras/mapas_da_obra.dart';
import 'package:namer_app/features/obra/config_da_obra_service.dart';
import 'package:namer_app/features/registro/domain/regras/atividades_descricoes.dart';
import 'package:namer_app/features/registro/domain/regras/vias_estaqueamento.dart';

// Uma obra sem pista dupla, em outro fuso e com um mapa só.
const _outraObra = ConfigDaObra(
  zonaUtm: ZonaUtm(23),
  trechosSemEstaca: ['Galpão de Apoio'],
  mapas: [
    MapaInfo('Lote_1', 'Mapa do lote 1',
        swE: 600000,
        swN: 7500000,
        neE: 601000,
        neN: 7501000,
        linhas: 4,
        colunas: 4),
  ],
  descricoesAtividades: {'Fundação': 'Estacas e blocos.'},
);

void main() {
  test('a config da obra atual volta igual do JSON', () {
    final json = jsonEncode(configPadrao.paraJson());
    final volta = ConfigDaObra.deJson(jsonDecode(json) as Map<String, dynamic>);
    expect(jsonEncode(volta.paraJson()), json);
  });

  test('config vazia ou nula do servidor vale a obra atual', () {
    expect(configDoServidor(null), same(configPadrao));
    expect(configDoServidor(<String, dynamic>{}), same(configPadrao));
  });

  test('config parcial de outra obra não herda os mapas nem as vias desta', () {
    final config = ConfigDaObra.deJson({'fuso_utm': 23});
    expect(config.mapas, isEmpty);
    expect(config.vias, isNull);
    expect(config.zonaUtm, const ZonaUtm(23));
  });

  group('outra obra', () {
    test('sem pista dupla o formulário nunca pede a via', () {
      expect(_outraObra.trechoTemVia(null), isFalse);
      expect(_outraObra.trechoTemVia('Lote 1'), isFalse);
      expect(_outraObra.estacaDaSerieSul(2500), isFalse);
    });

    test('as áreas sem estaca são as da obra, sem depender de acento', () {
      expect(_outraObra.trechoTemEstaca('GALPAO DE APOIO'), isFalse);
      expect(_outraObra.trechoTemEstaca('Lote 1'), isTrue);
      expect(_outraObra.trechoTemEstaca('PATIO DE VIGAS'), isTrue);
    });

    test('os mapas e as descrições são os da obra', () {
      expect(_outraObra.mapas.map((m) => m.nome), ['Lote_1']);
      expect(_outraObra.ehNomeDeMapa('D2'), isFalse);
      expect(_outraObra.descricaoDaAtividade('Fundação'), 'Estacas e blocos.');
      expect(_outraObra.descricaoDaAtividade('Drenagem'), isNull);
    });

    test('as coordenadas usam o fuso da obra', () {
      // E = 500000 é o meridiano central: -45° no fuso 23, -39° no 24.
      expect(utmParaLatLng(500000, 7800000, zona: _outraObra.zonaUtm).longitude,
          closeTo(-45, 1e-6));
      expect(
          utmParaLatLng(500000, 7800000, zona: configPadrao.zonaUtm).longitude,
          closeTo(-39, 1e-6));
    });
  });

  test('a obra em uso avisa quando muda e volta com vias, fuso e mapas', () {
    final obra = ObraAtual();
    var avisos = 0;
    obra.addListener(() => avisos++);

    obra.definir(_outraObra);
    expect(obra.config.zonaUtm, const ZonaUtm(23));
    obra.definir(_outraObra);
    obra.definir(configPadrao);

    expect(avisos, 2);
    expect(obra.config.viaSul, 'Via 01 Sul');
    expect(obra.config.viaNorte, 'Via 02 Norte');
    expect(obra.config.zonaUtm, const ZonaUtm(24));
    expect(obra.config.mapas.map((m) => m.nome), contains('D2'));
  });
}
