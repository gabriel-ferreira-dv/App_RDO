import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/features/notificacoes/avisos_service.dart';
import 'package:namer_app/features/notificacoes/presentation/viewmodels/atualizacoes_view_model.dart';
import 'package:namer_app/features/sincronizacao/atualizacao_app_service.dart';
import 'package:namer_app/features/sincronizacao/atualizacao_dados_service.dart';

const _versao = VersaoPublicada(
    codigo: 9, nome: '1.4.0', arquivo: 'rdo.apk', minima: 1, novidades: '');

class _Servidor {
  var dados = const ResultadoVerificacao(csvsAtualizados: []);
  AtualizacaoDisponivel? app;
  String? erroDoMapa;
  var leiturasDoHistorico = 0;

  AtualizacoesViewModel criar() => AtualizacoesViewModel(
        listarAvisos: () async {
          leiturasDoHistorico++;
          return const [
            Aviso(id: 1, titulo: 'Mapa', corpo: '', criadoEm: '2026-07-15')
          ];
        },
        verificarDados: () async => dados,
        verificarApp: () async => app,
        versaoInstalada: () async => '1.3.0+8',
        baixarMapa: (nome, aoProgredir) async {
          aoProgredir(1);
          return erroDoMapa;
        },
        mapaBaixado: (nome) => false,
        baixarVersao: (versao, {aoProgredir}) async => null,
      );
}

void main() {
  late _Servidor servidor;

  setUp(() => servidor = _Servidor());

  test('nada novo: tudo atualizado, com a versão instalada', () async {
    final vm = servidor.criar();
    await vm.carregar();
    expect(vm.status, 'Tudo atualizado — nada novo no servidor');
    expect(vm.versaoInstalada, '1.3.0+8');
    expect(vm.avisos, hasLength(1));
    expect(vm.buscando, isFalse);
  });

  test('CSVs baixados aparecem no status', () async {
    servidor.dados =
        const ResultadoVerificacao(csvsAtualizados: ['estacas', 'KM']);
    final vm = servidor.criar();
    await vm.buscar();
    expect(vm.status, 'Dados atualizados: estacas, KM');
  });

  test('mapa ou app novo: há o que baixar', () async {
    servidor.app = const AtualizacaoDisponivel(_versao, obrigatoria: false);
    final vm = servidor.criar();
    await vm.buscar();
    expect(vm.status, 'Há atualização disponível para baixar');
    expect(vm.atualizacaoApp!.versao.nome, '1.4.0');
  });

  test('erro da verificação vai direto para o status', () async {
    servidor.dados = const ResultadoVerificacao(
        csvsAtualizados: ['estacas'], erro: 'Sem internet');
    final vm = servidor.criar();
    await vm.buscar();
    expect(vm.status, 'Sem internet');
  });

  test('mapa baixado sai da lista; com erro, fica', () async {
    servidor.dados = const ResultadoVerificacao(
        csvsAtualizados: [], overlaysNovos: ['satelite', 'projeto']);
    final vm = servidor.criar();
    await vm.buscar();

    servidor.erroDoMapa = 'Sem espaço';
    expect(await vm.baixarMapa('satelite', (_) {}), 'Sem espaço');
    expect(vm.mapasDisponiveis, ['satelite', 'projeto']);

    servidor.erroDoMapa = null;
    final progresso = <double>[];
    expect(await vm.baixarMapa('satelite', progresso.add), isNull);
    expect(vm.mapasDisponiveis, ['projeto']);
    expect(progresso, [1]);
  });
}
