part of 'fabrica_de_view_models.dart';

mixin _FabricaDaEquipe {
  Servicos get _s;

  ParalisacoesViewModel abaDeParalisacoes(Usuario usuario) =>
      ParalisacoesViewModel(
        relogio: _s.turnoDoUsuario.relogioDe(usuario),
        mudancasNoTurno: _s.turnoNoturno.mudancas,
      );

  ParalisacoesDoDiaViewModel paralisacoesDoDia({
    required Usuario usuario,
    DateTime? dia,
    VoidCallback? aoMudar,
  }) =>
      ParalisacoesDoDiaViewModel(
        carregarDoDia: CarregarParalisacoesDoDia(_s.paralisacoes),
        retomarServico: RetomarServico(_s.paralisacoes),
        usuarioId: usuario.id!,
        relogio: _s.turnoDoUsuario.relogioDe(usuario),
        dia: dia,
        // O supervisor vê a mudança assim que houver rede.
        aoMudarDados: () {
          _s.sincronizacao.sincronizar();
          aoMudar?.call();
        },
      );

  ParalisacaoFormViewModel formularioDeParalisacao({
    required int usuarioId,
    required DateTime dia,
    required bool noturno,
    Paralisacao? paralisacao,
  }) =>
      ParalisacaoFormViewModel(
        salvarParalisacao: SalvarParalisacao(_s.paralisacoes),
        repositorio: _s.paralisacoes,
        carregarTrechos: _s.catalogo.trechos,
        carregarKms: _s.catalogo.kms,
        usuarioId: usuarioId,
        dia: dia,
        noturno: noturno,
        existente: paralisacao,
      );

  HistoricoViewModel historico(Usuario usuario) => HistoricoViewModel(
        repositorio: _s.historico,
        usuarioId: usuario.id!,
        // A correção vai para o servidor assim que houver rede.
        aoCorrigir: _s.sincronizacao.sincronizar,
      );

  RegistrosDosUsuariosViewModel registrosDosUsuarios() =>
      RegistrosDosUsuariosViewModel(
        carregarDoDia: CarregarRegistrosDosUsuarios(_s.admin),
        repositorio: _s.admin,
      );

  SupervisorViewModel supervisor(Usuario usuario) => SupervisorViewModel(
        equipe: _s.equipe,
        registros: _s.registrosDaEquipe,
        carregarDia: CarregarDiaDaEquipe(_s.registrosDaEquipe,
            ehNoturno: _s.turnoNoturno.ehNoturno),
        baixarFotos: BaixarFotosDoConsolidado(_s.registrosDaEquipe),
        gerarPdf: ({
          required resumos,
          required fotos,
          required supervisor,
          required dia,
        }) =>
            gerarPdfDaEquipe(
          resumos: resumos,
          fotos: fotos,
          supervisor: supervisor,
          dia: dia,
          mapaDoRelatorio: _s.mapaDoRelatorio,
        ),
        matricula: () => _s.turnoDoUsuario.matriculaDe(usuario),
        supervisorNome: usuario.nome,
        relogio: _s.turnoDoUsuario.relogioDe(usuario),
        // O banco lê a matrícula de dentro do token, e quem é da noite muda o
        // dia de cada um.
        prepararSessao: () async {
          await _s.auth.sincronizarPerfil();
          await _s.turnoNoturno.sincronizar();
        },
      );

  MontarEquipeViewModel montarEquipe(
          String supervisorMatricula, List<EncarregadoDaEquipe> equipeAtual) =>
      MontarEquipeViewModel(
        repositorio: _s.equipe,
        supervisorMatricula: supervisorMatricula,
        equipeAtual: equipeAtual,
      );

  MapaAvancoViewModel mapaDaEquipe(List<String> matriculas) =>
      MapaAvancoViewModel(
        estacasDoProjeto: _s.navegacao.todas,
        registrosDaEquipe: (desde) =>
            _s.registrosDaEquipe.registrosDoPeriodo(matriculas, desde: desde),
      );

  MapaAvancoViewModel mapaDoEncarregado(Usuario usuario, {DateTime? dia}) =>
      MapaAvancoViewModel(
        estacasDoProjeto: _s.navegacao.todas,
        registrosDoDia: RegistrosDoAparelhoNoDia(
          _s.registros,
          usuarioId: usuario.id!,
          nome: usuario.nome,
          matricula: _s.turnoDoUsuario.matriculaDe(usuario),
          noturno: () => _s.turnoDoUsuario.ehNoturno(usuario),
        ).call,
        relogio: _s.turnoDoUsuario.relogioDe(usuario),
        dia: dia,
      );
}
