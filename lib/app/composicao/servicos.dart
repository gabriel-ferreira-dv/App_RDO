import '../../core/dados_remotos.dart';
import '../../core/database/db_helper.dart';
import '../../core/localizacao_service.dart';
import '../../core/obra/filial_do_usuario.dart';
import '../../core/obra/obra_atual.dart';
import '../../core/rede/cliente_http.dart';
import '../../core/theme/modo_do_tema.dart';
import '../../features/admin/data/datasources/admin_local_datasource.dart';
import '../../features/admin/data/datasources/admin_remoto_datasource.dart';
import '../../features/admin/data/repositories/admin_repository_impl.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../../features/auth/auth_service.dart';
import '../../features/historico/data/repositories/historico_repository_impl.dart';
import '../../features/historico/domain/repositories/historico_repository.dart';
import '../../features/inicio/inicio_service.dart';
import '../../features/mapa/data/datasources/mapas_do_projeto.dart';
import '../../features/mapa/data/datasources/navegacao_estacas_service.dart';
import '../../features/mapa/data/datasources/permissao_mapas_service.dart';
import '../../features/notificacoes/avisos_service.dart';
import '../../features/notificacoes/lembretes_service.dart';
import '../../features/notificacoes/mensagens_service.dart';
import '../../features/obra/config_da_obra_service.dart';
import '../../features/paralisacao/data/datasources/paralisacao_local_datasource.dart';
import '../../features/paralisacao/data/repositories/paralisacao_repository_impl.dart';
import '../../features/paralisacao/domain/repositories/paralisacao_repository.dart';
import '../../features/privacidade/data/datasources/aviso_local_datasource.dart';
import '../../features/privacidade/data/datasources/aviso_remoto_datasource.dart';
import '../../features/privacidade/data/repositories/aviso_de_privacidade_repository_impl.dart';
import '../../features/privacidade/domain/repositories/aviso_de_privacidade_repository.dart';
import '../../features/registro/data/datasources/csv_dados_datasource.dart';
import '../../features/registro/data/datasources/edicao_registro_service.dart';
import '../../features/registro/data/datasources/estaqueamento_service.dart';
import '../../features/registro/data/datasources/sugestao_gps_service.dart';
import '../../features/registro/data/repositories/catalogo_da_obra_csv.dart';
import '../../features/registro/data/repositories/registro_repository_impl.dart';
import '../../features/registro/domain/repositories/catalogo_da_obra.dart';
import '../../features/registro/domain/repositories/registro_repository.dart';
import '../../features/relatorio/clima_service.dart';
import '../../features/relatorio/equipe_simova_service.dart';
import '../../features/relatorio/mapa_do_relatorio.dart';
import '../../features/relatorio/relatorio_service.dart';
import '../../features/relatorio/turno_do_usuario.dart';
import '../../features/relatorio/turno_noturno.dart';
import '../../features/sincronizacao/atualizacao_app_service.dart';
import '../../features/sincronizacao/atualizacao_dados_service.dart';
import '../../features/sincronizacao/envio_em_segundo_plano.dart';
import '../../features/sincronizacao/sincronizacao_service.dart';
import '../../features/supervisor/data/datasources/equipe_supabase.dart';
import '../../features/supervisor/data/datasources/registros_equipe_supabase.dart';
import '../../features/supervisor/data/repositories/equipe_repository_impl.dart';
import '../../features/supervisor/data/repositories/registros_da_equipe_repository_impl.dart';
import '../../features/supervisor/domain/repositories/equipe_repository.dart';
import '../../features/supervisor/domain/repositories/registros_da_equipe_repository.dart';

// Monta, uma vez só, tudo de que o app precisa. O envio em segundo plano
// (WorkManager, sem árvore de widgets) monta o seu.
class Servicos {
  Servicos() {
    http = ClienteHttp();
    db = DbHelper();
    filial = FilialDoUsuario();
    obraAtual = ObraAtual();
    dadosRemotos = DadosRemotos();
    planilhas = PlanilhasDaObra(dadosRemotos);
    auth = AuthService(db);
    modoDoTema = ModoDoTema();
    localizacao = LocalizacaoService();
    permissaoMapas = PermissaoMapasService(obraAtual);
    turnoNoturno = TurnoNoturnoService();
    turnoDoUsuario = TurnoDoUsuario(auth, turnoNoturno);
    lembretes = LembretesService();
    mensagens = MensagensService();
    avisos = AvisosService(db);
    clima = ClimaService(http);
    equipeSimova = EquipeSimovaService();

    estacas = EstaqueamentoService(obraAtual, planilhas);
    sugestaoGps =
        SugestaoGpsService(estacas, localizacao, obraAtual, planilhas);
    navegacao = NavegacaoEstacasService(estacas, sugestaoGps, obraAtual);
    edicao = EdicaoRegistroService(db);
    configDaObra = ConfigDaObraService(filial, obraAtual,
        estacas: estacas, sugestaoGps: sugestaoGps, navegacao: navegacao);
    mapasDoProjeto = MapasDoProjeto(
      obra: obraAtual,
      permissao: permissaoMapas,
      dados: dadosRemotos,
      localizacao: localizacao,
    );

    atualizacaoDados = AtualizacaoDadosService(
      filial,
      obra: obraAtual,
      dados: dadosRemotos,
      http: http,
      avisos: avisos,
      permissaoMapas: permissaoMapas,
      sugestaoGps: sugestaoGps,
      navegacao: navegacao,
    );
    atualizacaoApp = AtualizacaoAppService(atualizacaoDados);
    sincronizacao = SincronizacaoService(
      configDaObra: configDaObra,
      filial: filial,
      auth: auth,
      db: db,
      edicao: edicao,
    );
    envio = EnvioEmSegundoPlano(sincronizacao);

    registros = RegistroRepositoryImpl(db);
    catalogo = CatalogoDaObraCsv(planilhas);
    paralisacoes = ParalisacaoRepositoryImpl(ParalisacaoSqflite(db));
    mapaDoRelatorio = MapaDoRelatorio(
      estacasDoProjeto: navegacao.todas,
      pecasDoProjeto: mapasDoProjeto.pecasEm,
    );
    relatorio = RelatorioService(
      db: db,
      registros: registros,
      paralisacoes: paralisacoes,
      mapa: mapaDoRelatorio,
    );
    inicio = InicioService(
      registros: registros,
      paralisacoes: paralisacoes,
      ehNoturno: turnoDoUsuario.ehNoturno,
    );

    avisoDePrivacidade = const AvisoDePrivacidadeRepositoryImpl(
      remoto: AvisoRemotoSupabase(),
      local: AvisoLocalPrefs(),
    );
    historico = HistoricoRepositoryImpl(
      fotosDoUsuario: registros.listarFotosComContexto,
      camposDe: edicao.campos,
      editar: edicao.editar,
    );
    registrosDaEquipe = RegistrosDaEquipeRepositoryImpl(
      remoto: const RegistrosEquipeSupabase(),
      efetivoDoDia: equipeSimova.equipesDoDia,
    );
    equipe = EquipeRepositoryImpl(
      remota: const EquipeSupabase(),
      encarregadosDoApontamento: equipeSimova.listarEncarregados,
    );
    admin = AdminRepositoryImpl(
      remoto: const AdminRemotoSupabase(),
      local: const AdminLocalPrefs(),
      ehNoturno: turnoNoturno.ehNoturno,
      caminhosDasFotos: registrosDaEquipe.caminhosDasFotos,
      corrigirNoServidor: registrosDaEquipe.corrigir,
    );
  }

  late final ClienteHttp http;
  late final DbHelper db;
  late final FilialDoUsuario filial;
  late final ObraAtual obraAtual;
  late final DadosRemotos dadosRemotos;
  late final PlanilhasDaObra planilhas;
  late final AuthService auth;
  late final ModoDoTema modoDoTema;
  late final LocalizacaoService localizacao;
  late final PermissaoMapasService permissaoMapas;
  late final TurnoNoturnoService turnoNoturno;
  late final TurnoDoUsuario turnoDoUsuario;
  late final LembretesService lembretes;
  late final MensagensService mensagens;
  late final AvisosService avisos;
  late final ClimaService clima;
  late final EquipeSimovaService equipeSimova;
  late final EstaqueamentoService estacas;
  late final SugestaoGpsService sugestaoGps;
  late final NavegacaoEstacasService navegacao;
  late final MapasDoProjeto mapasDoProjeto;
  late final EdicaoRegistroService edicao;
  late final ConfigDaObraService configDaObra;
  late final AtualizacaoDadosService atualizacaoDados;
  late final AtualizacaoAppService atualizacaoApp;
  late final SincronizacaoService sincronizacao;
  late final EnvioEmSegundoPlano envio;
  late final RegistroRepository registros;
  late final CatalogoDaObra catalogo;
  late final ParalisacaoRepository paralisacoes;
  late final MapaDoRelatorio mapaDoRelatorio;
  late final RelatorioService relatorio;
  late final InicioService inicio;
  late final AvisoDePrivacidadeRepository avisoDePrivacidade;
  late final HistoricoRepository historico;
  late final RegistrosDaEquipeRepository registrosDaEquipe;
  late final EquipeRepository equipe;
  late final AdminRepository admin;
}
