part of 'fabrica_de_view_models.dart';

mixin _FabricaDoRegistro {
  Servicos get _s;

  FormularioDeRegistro formularioDeRegistro() => FormularioDeRegistro(
        catalogo: _s.catalogo,
        estacas: _s.estacas,
        localizacao: _s.sugestaoGps,
        registros: _s.registros,
        ditado: DitadoPorVoz(),
        obra: _s.obraAtual,
      );

  EditarRegistroViewModel editarRegistro(CamposDoRegistro campos) =>
      EditarRegistroViewModel(
        catalogo: _s.catalogo,
        estacas: _s.estacas,
        obra: _s.obraAtual,
        original: campos,
      );

  ImportarAtividadeViewModel importarAtividade(Usuario usuario) =>
      ImportarAtividadeViewModel(
          registros: _s.registros, usuarioId: usuario.id!);

  CameraViewModel camera({
    required TextosDoCarimbo textos,
    int? registroId,
    SalvarFoto? aoSalvarFoto,
  }) =>
      CameraViewModel(
        localizacao: () => pegarLocalizacao(_s.localizacao),
        medir: dimensoesImagem,
        aquecer: aquecerCachesParaFoto,
        gravar: GravacaoDaFoto(
          registros: _s.registros,
          textos: textos,
          registroId: registroId,
          aoSalvar: aoSalvarFoto,
        ).gravar,
        centroDoMiniMapa: () => _s.mapasDoProjeto.locAtual,
      );

  MapaViewModel mapa() => MapaViewModel(
        posicao: _s.localizacao.posicao,
        mudancasNosMapas: Listenable.merge([
          _s.permissaoMapas.grupos,
          _s.obraAtual,
        ]),
        zonaUtm: () => _s.obraAtual.config.zonaUtm,
      );

  EscolhaDeEstacaViewModel escolhaDeEstaca(EstacaNavegavel? destinoAtual) =>
      EscolhaDeEstacaViewModel(
        repositorio: _s.navegacao,
        destinoAtual: destinoAtual,
      );

  RelatorioViewModel relatorio(Usuario usuario) => RelatorioViewModel(
        noturno: () => _s.turnoDoUsuario.ehNoturno(usuario),
        temFotos: (dia, noturno) async => (await _s.relatorio
                .buscarGruposDoDia(usuario.id!, dia, noturno: noturno))
            .isNotEmpty,
        temParadas: (dia, noturno) async => (await _s.paralisacoes
                .listarDoDia(usuario.id!, dia, noturno: noturno))
            .isNotEmpty,
      );

  RelatorioFormViewModel relatorioForm(Usuario usuario, DateTime dia) =>
      RelatorioFormViewModel(
        encarregado: usuario.nome,
        dia: dia,
        usuarioId: usuario.id!,
        noturno: () => _s.turnoDoUsuario.ehNoturno(usuario),
        infoSalva: () => _s.relatorio.buscarInfoDoDia(usuario.id!, dia),
        salvarInfo: _s.relatorio.salvarInfoDoDia,
        posicaoDasFotos: (noturno) =>
            _s.relatorio.posicaoDoDia(usuario.id!, dia, noturno: noturno),
        posicaoDoGps: () async {
          final gps = await _s.localizacao
              .posicaoConfiavel(espera: const Duration(seconds: 3));
          return gps == null
              ? null
              : (latitude: gps.latitude, longitude: gps.longitude);
        },
        sugerirClima: _s.clima.sugerir,
        // Relê a matrícula do servidor antes de buscar.
        equipeDoApontamento: () async {
          final perfil = await _s.auth.sincronizarPerfil();
          return _s.equipeSimova.buscar(
            matricula: perfil?.matricula ?? usuario.matricula,
            dia: dia,
          );
        },
        aoSalvar: _s.sincronizacao.sincronizar,
        gerarPdf: (info, noturno) => _s.relatorio.gerarRelatorioDoDia(
          usuarioId: usuario.id!,
          dia: dia,
          nomeUsuario: usuario.nome,
          info: info,
          noturno: noturno,
        ),
      );
}
