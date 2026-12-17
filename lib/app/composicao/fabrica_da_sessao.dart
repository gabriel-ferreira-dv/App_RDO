part of 'fabrica_de_view_models.dart';

mixin _FabricaDaSessao {
  Servicos get _s;

  LoginViewModel login() => LoginViewModel(
        entrar: _s.auth.login,
        cadastrar: (nome, email, senha, matricula) =>
            _s.auth.cadastrar(nome, email, senha, matricula: matricula),
        usuarioLogado: () => _s.auth.usuarioLogado,
      );

  TrocaDeSenhaViewModel trocaDeSenha() =>
      TrocaDeSenhaViewModel(trocarSenha: _s.auth.trocarSenha);

  HomeViewModel home(Usuario usuario, {required DefinirEquipe aoMudarEquipe}) =>
      HomeViewModel(
        usuario: usuario,
        filial: () => _s.filial.codigo,
        baixarVersao: _s.atualizacaoApp.baixarEInstalar,
        centroDoMiniMapa: () => _s.mapasDoProjeto.locAtual,
        aoAbrir: [
          aquecerProcessadorFoto,
          _s.edicao.refazerCarimbosPendentes,
          _s.turnoNoturno.sincronizar,
          // Lembrete diário.
          () => _s.lembretes.agendarLembretesDiarios(usuario.nome),
        ],
        sincronizar: _s.sincronizacao.sincronizar,
        conexao: Connectivity().onConnectivityChanged.map((resultados) =>
            resultados.any((r) => r != ConnectivityResult.none)),
        sincronizarObra: _s.configDaObra.sincronizar,
        sincronizarMapas: _s.permissaoMapas.sincronizar,
        verificarDados: _s.atualizacaoDados.verificarEAtualizarCsvs,
        avisoPendente: () => BuscarAvisoPendente(_s.avisoDePrivacidade)(
            email: usuario.email, filial: _s.filial.codigo),
        verificarApp: _s.atualizacaoApp.verificar,
        mensagensNovas: () => _s.mensagens.buscarNovas(usuario.email),
        notificarMensagem: (m) =>
            _s.lembretes.exibirMensagemDoGestor(m.id, m.titulo, m.corpo),
        sincronizarPerfil: _s.auth.sincronizarPerfil,
        sessaoPrecisaRenovar: () => _s.auth.sessaoPrecisaRenovar,
        equipeDe: _s.equipe.equipeDe,
        aoMudarEquipe: aoMudarEquipe,
        souAdmin: _s.admin.souAdmin,
        estaParadoAgora: () => EstaParadoAgora(_s.paralisacoes)(usuario.id!,
            noturno: _s.turnoDoUsuario.ehNoturno(usuario)),
      );

  InicioViewModel inicio(Usuario usuario) => InicioViewModel(
        resumoDoDia: () => _s.inicio.resumoDoDia(usuario),
        envio: _s.sincronizacao.estado,
        atualizarPendentes: _s.sincronizacao.atualizarPendentes,
        sincronizar: _s.sincronizacao.sincronizar,
      );

  EstadoDoEnvioViewModel estadoDoEnvio() => EstadoDoEnvioViewModel(
        estado: _s.sincronizacao.estado,
        idDoAparelho: _s.sincronizacao.idDoAparelho,
        atualizarPendentes: _s.sincronizacao.atualizarPendentes,
        sincronizar: _s.sincronizacao.sincronizar,
      );

  AtualizacoesViewModel atualizacoes() => AtualizacoesViewModel(
        listarAvisos: _s.avisos.listar,
        verificarDados: _s.atualizacaoDados.verificarEAtualizarCsvs,
        verificarApp: _s.atualizacaoApp.verificar,
        versaoInstalada: _s.atualizacaoApp.versaoInstalada,
        baixarMapa: (nome, aoProgredir) => _s.atualizacaoDados
            .baixarOverlay(nome: nome, aoProgredir: aoProgredir),
        mapaBaixado: _s.dadosRemotos.mapaBaixado,
        baixarVersao: _s.atualizacaoApp.baixarEInstalar,
      );

  PrivacidadeViewModel privacidade({
    String email = '',
    AvisoDePrivacidade? avisoPendente,
  }) =>
      PrivacidadeViewModel(
        carregarAviso: CarregarAvisoDePrivacidade(_s.avisoDePrivacidade),
        confirmarLeitura: ConfirmarLeituraDoAviso(_s.avisoDePrivacidade),
        filial: _s.filial.codigo,
        email: email,
        avisoPendente: avisoPendente,
      );
}
