import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/features/relatorio/clima_service.dart';
import 'package:namer_app/features/relatorio/equipe_simova_service.dart';
import 'package:namer_app/features/relatorio/models/catalogos_do_rdo.dart';
import 'package:namer_app/features/relatorio/models/relatorio_diario_info.dart';
import 'package:namer_app/features/relatorio/presentation/viewmodels/relatorio_form_view_model.dart';
import 'package:namer_app/features/relatorio/presentation/viewmodels/relatorio_view_model.dart';

RelatorioDiarioInfo _salva({String equipe = '', String climaManha = ''}) =>
    RelatorioDiarioInfo(
      usuarioId: 1,
      data: '2026-07-15',
      encarregado: 'Ana',
      equipe: equipe,
      ddsTema: 'EPI',
      horarioInicio: '06:30',
      horarioFim: '16:00',
      maquinasEquipamentos: '',
      climaManha: climaManha,
    );

const _bomEChuvoso = {
  'Manhã': ClimaDoPeriodo('Bom', 0),
  'Tarde': ClimaDoPeriodo('Chuvoso', 12),
};

class _Form {
  RelatorioDiarioInfo? salva;
  Posicao? posicaoDasFotos = (latitude: -19.9, longitude: -40.4);
  Posicao? gps;
  Future<Map<String, ClimaDoPeriodo>?> Function() clima =
      () async => _bomEChuvoso;
  ResultadoEquipe equipe = const ResultadoEquipe.ok([]);
  final salvas = <RelatorioDiarioInfo>[];
  final buscasDoClima = <double>[];
  var envios = 0;

  RelatorioFormViewModel criar() => RelatorioFormViewModel(
        encarregado: 'Ana',
        dia: DateTime(2026, 7, 15),
        usuarioId: 1,
        noturno: () => false,
        infoSalva: () async => salva,
        salvarInfo: (info) async => salvas.add(info),
        posicaoDasFotos: (_) async => posicaoDasFotos,
        posicaoDoGps: () async => gps,
        sugerirClima: ({
          required dia,
          required latitude,
          required longitude,
          incluirNoite = false,
        }) {
          buscasDoClima.add(latitude);
          return clima();
        },
        equipeDoApontamento: () async => equipe,
        aoSalvar: () => envios++,
        gerarPdf: (info, noturno) async => null,
      );
}

void main() {
  group('Escolha do dia', () {
    test('com foto abre sem olhar as paradas', () async {
      var paradas = 0;
      final vm = RelatorioViewModel(
        noturno: () => false,
        temFotos: (dia, noturno) async => true,
        temParadas: (dia, noturno) async => paradas++ > 0,
      );
      expect(await vm.conferirDia(), isTrue);
      expect(paradas, 0);
      expect(vm.verificando, isFalse);
    });

    test('dia só de paralisação também abre; vazio não', () async {
      var temParadas = true;
      final turnos = <bool>[];
      final vm = RelatorioViewModel(
        noturno: () => true,
        temFotos: (dia, noturno) async {
          turnos.add(noturno);
          return false;
        },
        temParadas: (dia, noturno) async => temParadas,
      );
      expect(await vm.conferirDia(), isTrue);
      temParadas = false;
      expect(await vm.conferirDia(), isFalse);
      expect(turnos, [true, true]);
    });
  });

  group('Formulário do RDO', () {
    late _Form f;

    setUp(() => f = _Form());

    test('sem nada salvo, já traz o clima da região', () async {
      final vm = f.criar();
      await vm.carregar();
      expect(vm.carregando, isFalse);
      expect(vm.clima, {'Manhã': 'Bom', 'Tarde': 'Chuvoso', 'Noite': null});
    });

    test('clima salvo não é trocado ao abrir', () async {
      f.salva = _salva(climaManha: 'Nublado');
      final vm = f.criar();
      await vm.carregar();
      expect(vm.clima['Manhã'], 'Nublado');
      expect(f.buscasDoClima, isEmpty);
      expect(vm.horarioInicio, const TimeOfDay(hour: 6, minute: 30));
    });

    test('a automática só completa o vazio; o botão substitui', () async {
      final resposta = Completer<Map<String, ClimaDoPeriodo>?>();
      f.clima = () => resposta.future;
      final vm = f.criar();
      final abrindo = vm.carregar();
      await pumpEventQueue();
      vm.escolherClima('Manhã', 'Nublado');
      resposta.complete(_bomEChuvoso);
      await abrindo;
      expect(vm.clima['Manhã'], 'Nublado');
      expect(vm.clima['Tarde'], 'Chuvoso');

      f.clima = () async => _bomEChuvoso;
      expect(await vm.sugerirClima(), isNull);
      expect(vm.clima['Manhã'], 'Bom');
    });

    test('sem as fotos do dia usa o GPS; sem nenhum, só o botão avisa',
        () async {
      f
        ..posicaoDasFotos = null
        ..gps = (latitude: -20.1, longitude: -40.2);
      await f.criar().carregar();
      expect(f.buscasDoClima, [-20.1]);

      f.gps = null;
      final vm = f.criar();
      await vm.carregar();
      expect(vm.clima.values, everyElement(isNull));
      expect(await vm.sugerirClima(), 'Sem localização para buscar o tempo');
    });

    test('reabre a equipe do apontamento salva', () async {
      f.salva = _salva(equipe: '3 - OPERADOR DE ROLO\n2 - Carpinteiro');
      final vm = f.criar();
      await vm.carregar();
      expect(vm.equipeManual, isFalse);
      expect(vm.equipeDoApontamento!.map((e) => e.linha),
          ['3 - OPERADOR DE ROLO', '2 - Carpinteiro']);
    });

    test('reabre a equipe digitada nos campos', () async {
      f.salva = _salva(equipe: '2 - Carpinteiro\n1 - Armador');
      final vm = f.criar();
      await vm.carregar();
      expect(vm.equipeManual, isTrue);
      expect(vm.quantidadeNaEquipe('Carpinteiro'), '2');
      expect(vm.quantidadeNaEquipe('Greidista'), '');
    });

    test('salvar monta as linhas com quantidade e avisa o envio', () async {
      final vm = f.criar();
      await vm.carregar();
      vm
        ..usarEquipeManual(true)
        ..mudarQuantidadeNaEquipe('Carpinteiro', '2')
        ..mudarQuantidadeNaEquipe('Armador', '0')
        ..mudarQuantidadeDeMaquinas(tiposDeMaquinas.first, ' 1 ')
        ..mudarDdsTema('  EPI  ')
        ..escolherHorario(const TimeOfDay(hour: 6, minute: 5), inicio: true);
      final info = await vm.salvar();

      expect(info.data, '2026-07-15');
      expect(info.equipe, '2 - Carpinteiro');
      expect(info.maquinasEquipamentos, '1 - ${tiposDeMaquinas.first}');
      expect(info.ddsTema, 'EPI');
      expect((info.horarioInicio, info.horarioFim), ('06:05', '17:00'));
      expect((info.climaManha, info.climaNoite), ('Bom', ''));
      expect(f.salvas, [info]);
      expect(f.envios, 1);
      expect(vm.salvando, isFalse);
    });

    test('equipe do apontamento entra no salvar', () async {
      f.equipe = const ResultadoEquipe.ok(
          [FuncaoEquipe(funcao: 'OPERADOR', quantidade: 3)]);
      final vm = f.criar();
      expect(await vm.buscarEquipeDoApontamento(), isNull);
      expect((await vm.salvar()).equipe, '3 - OPERADOR');
    });

    test('sem apontamento no dia, o aviso traz os dias que têm', () async {
      f.equipe = const ResultadoEquipe.falha('Sem apontamento neste dia',
          diasComApontamento: ['14/07', '13/07']);
      final aviso = await f.criar().buscarEquipeDoApontamento();
      expect(aviso!.texto,
          'Sem apontamento neste dia.\nVocê tem apontamento em: 14/07, 13/07');
      expect(aviso.duracao, const Duration(seconds: 10));
    });
  });
}
