import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:namer_app/features/auth/models/usuario.dart';
import 'package:namer_app/features/inicio/inicio_service.dart';
import 'package:namer_app/features/inicio/presentation/viewmodels/home_view_model.dart';
import 'package:namer_app/features/inicio/presentation/viewmodels/inicio_view_model.dart';
import 'package:namer_app/features/sincronizacao/atualizacao_dados_service.dart';
import 'package:namer_app/features/sincronizacao/sincronizacao_service.dart';
import 'package:namer_app/features/supervisor/domain/entities/encarregado_da_equipe.dart';

Usuario _usuario({String perfil = ''}) => Usuario(
    id: 7,
    nome: 'Ana Souza',
    email: 'ana@obra.com',
    senhaHash: '',
    matricula: '051',
    perfil: perfil,
    criadoEm: '');

const _equipe = [EncarregadoDaEquipe(matricula: '052', nome: 'Bia')];

class _Casca {
  final conexao = StreamController<bool>.broadcast();
  final rotinas = <String>[];
  final equipesDefinidas = <(List<EncarregadoDaEquipe>, bool)>[];
  var sincronizacoes = 0;
  Usuario? perfil;
  var sessaoExpirada = false;
  var admin = false;
  var parado = false;

  HomeViewModel criar(Usuario usuario) => HomeViewModel(
        usuario: usuario,
        filial: () => '0101',
        baixarVersao: (versao, {aoProgredir}) async => null,
        centroDoMiniMapa: () => const LatLng(-19.9, -40.4),
        aoAbrir: [() async => rotinas.add('carimbos')],
        sincronizar: () async => sincronizacoes++,
        conexao: conexao.stream,
        sincronizarObra: () async {},
        sincronizarMapas: () async {},
        verificarDados: () async =>
            const ResultadoVerificacao(csvsAtualizados: []),
        avisoPendente: () async => null,
        verificarApp: () async => null,
        mensagensNovas: () async => [],
        notificarMensagem: (_) {},
        sincronizarPerfil: () async => perfil,
        sessaoPrecisaRenovar: () => sessaoExpirada,
        equipeDe: (matricula) async => _equipe,
        aoMudarEquipe: (equipe, {required ehSupervisor}) =>
            equipesDefinidas.add((equipe, ehSupervisor)),
        souAdmin: () async => admin,
        estaParadoAgora: () async => parado,
      );
}

void main() {
  group('Casca', () {
    late _Casca casca;

    setUp(() => casca = _Casca());

    test('ao abrir sincroniza, e de novo quando a internet volta', () async {
      final vm = casca.criar(_usuario())..iniciar();
      await pumpEventQueue();
      expect(casca.rotinas, ['carimbos']);
      expect(casca.sincronizacoes, 1);

      casca.conexao.add(false);
      await pumpEventQueue();
      expect(casca.sincronizacoes, 1);
      casca.conexao.add(true);
      await pumpEventQueue();
      expect(casca.sincronizacoes, 2);

      vm.dispose();
      casca.conexao.add(true);
      await pumpEventQueue();
      expect(casca.sincronizacoes, 2);
    });

    test('promovido a supervisor: libera a Equipe e passa a equipe', () async {
      casca.perfil = _usuario(perfil: perfilSupervisor);
      final vm = casca.criar(_usuario())..iniciar();
      expect(await vm.sessaoExpirada, isFalse);
      expect(vm.ehSupervisor, isTrue);
      expect(casca.equipesDefinidas, [(_equipe, true)]);
    });

    test('perfil revogado com a Equipe aberta volta para o Início', () async {
      casca.perfil = _usuario();
      final vm = casca.criar(_usuario(perfil: perfilSupervisor))
        ..irPara(AbaDaHome.equipe)
        ..iniciar();
      await vm.sessaoExpirada;
      expect(vm.ehSupervisor, isFalse);
      expect(vm.aba, AbaDaHome.inicio);
      final (equipe, ehSupervisor) = casca.equipesDefinidas.single;
      expect(equipe, isEmpty);
      expect(ehSupervisor, isFalse);
    });

    test('sessão expirada: avisa e não mexe no perfil', () async {
      casca
        ..perfil = _usuario(perfil: perfilSupervisor)
        ..sessaoExpirada = true;
      final vm = casca.criar(_usuario())..iniciar();
      expect(await vm.sessaoExpirada, isTrue);
      expect(vm.ehSupervisor, isFalse);
      expect(casca.equipesDefinidas, isEmpty);
    });

    test('admin e parada aberta chegam depois de abrir', () async {
      casca
        ..admin = true
        ..parado = true;
      final vm = casca.criar(_usuario())..iniciar();
      await pumpEventQueue();
      expect(vm.ehAdmin, isTrue);
      expect(vm.paradoAgora, isTrue);
    });

    test('a parada é relida a cada troca de aba', () async {
      final vm = casca.criar(_usuario())..iniciar();
      await pumpEventQueue();
      expect(vm.paradoAgora, isFalse);
      casca.parado = true;
      vm.irPara(AbaDaHome.relatorio);
      await pumpEventQueue();
      expect(vm.paradoAgora, isTrue);
      expect(vm.titulo, 'Relatório do dia');
    });
  });

  group('Aba Início', () {
    test('conta os pendentes só antes da primeira rodada', () async {
      final envio = ValueNotifier(const EstadoDoEnvio());
      var contagens = 0;
      InicioViewModel criar() => InicioViewModel(
            resumoDoDia: () async => const ResumoDoDia(registros: 3),
            envio: envio,
            atualizarPendentes: () async => contagens++,
            sincronizar: () async {},
          );

      final vm = criar();
      await vm.carregar();
      expect(contagens, 1);
      expect(vm.resumo.registros, 3);

      envio.value = const EstadoDoEnvio(
          pendentes: (registros: 0, fotos: 0, paralisacoes: 0));
      await criar().carregar();
      expect(contagens, 1);
    });

    test('o envio em segundo plano redesenha a aba', () {
      final envio = ValueNotifier(const EstadoDoEnvio());
      final vm = InicioViewModel(
        resumoDoDia: () async => const ResumoDoDia(),
        envio: envio,
        atualizarPendentes: () async {},
        sincronizar: () async {},
      );
      var avisos = 0;
      vm.addListener(() => avisos++);
      envio.value = const EstadoDoEnvio(enviando: true);
      expect(avisos, 1);
      expect(vm.envio.enviando, isTrue);

      vm.dispose();
      envio.value = const EstadoDoEnvio();
      expect(avisos, 1);
    });
  });
}
