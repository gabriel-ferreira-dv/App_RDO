import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../app/rotas.dart';
import '../../../admin/presentation/pages/registros_dos_usuarios_page.dart';
import '../../../auth/models/usuario.dart';
import '../../../historico/presentation/pages/historico_page.dart';
import '../../../mapa/presentation/pages/map_page.dart';
import '../../../mapa/presentation/widgets/mini_mapa.dart';
import '../../../notificacoes/presentation/pages/atualizacoes_page.dart';
import '../../../paralisacao/presentation/pages/paralisacoes_page.dart';
import '../../../registro/presentation/pages/registro_page.dart';
import '../../../registro/presentation/viewmodels/formulario_de_registro.dart';
import '../../../relatorio/presentation/pages/relatorio_page.dart';
import '../../../supervisor/presentation/pages/supervisor_page.dart';
import '../../../tutorial/presentation/pages/tutorial_page.dart';
import '../viewmodels/home_view_model.dart';
import '../widgets/avisos_da_abertura.dart';
import '../widgets/barra_de_navegacao.dart';
import '../widgets/barra_do_topo_da_home.dart';
import '../widgets/menu_mais.dart';
import 'inicio_page.dart';

// O formulário do registro fica aqui, acima das abas: sobrevive à troca de
// aba.
class HomePage extends StatelessWidget {
  final List<CameraDescription> cameras;
  final Usuario usuario;
  final VoidCallback aoSair;

  const HomePage({
    super.key,
    required this.cameras,
    required this.usuario,
    required this.aoSair,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          // Já ao abrir: os trechos ficam prontos antes da aba Registro.
          lazy: false,
          create: (context) =>
              context.read<FabricaDeViewModels>().formularioDeRegistro()
                ..carregarTrechos(),
        ),
        ChangeNotifierProvider(
          create: (context) => context.read<FabricaDeViewModels>().home(
                usuario,
                aoMudarEquipe:
                    context.read<FormularioDeRegistro>().definirEquipe,
              )..iniciar(),
        ),
      ],
      child: HomeView(cameras: cameras, usuario: usuario, aoSair: aoSair),
    );
  }
}

class HomeView extends StatefulWidget {
  final List<CameraDescription> cameras;
  final Usuario usuario;
  final VoidCallback aoSair;

  const HomeView({
    super.key,
    required this.cameras,
    required this.usuario,
    required this.aoSair,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final _vm = context.read<HomeViewModel>();
  late final _formulario = context.read<FormularioDeRegistro>();

  @override
  void initState() {
    super.initState();
    acompanharAvisosDaAbertura(
      context,
      vm: _vm,
      aoAbrirAtualizacoes: _abrirAtualizacoes,
      aoSair: widget.aoSair,
    );
  }

  ItemDaBarra? _itemDaBarra(AbaDaHome aba) => switch (aba) {
        AbaDaHome.inicio => ItemDaBarra.inicio,
        AbaDaHome.historico => ItemDaBarra.historico,
        AbaDaHome.mapa => ItemDaBarra.mapa,
        AbaDaHome.registro => null,
        _ => ItemDaBarra.mais,
      };

  Future<void> _escolherNaBarra(ItemDaBarra item) async {
    switch (item) {
      case ItemDaBarra.inicio:
        _vm.irPara(AbaDaHome.inicio);
      case ItemDaBarra.historico:
        _vm.irPara(AbaDaHome.historico);
      case ItemDaBarra.mapa:
        _vm.irPara(AbaDaHome.mapa);
      case ItemDaBarra.mais:
        final opcao = await mostrarMenuMais(
          context,
          paradoAgora: _vm.paradoAgora,
          ehSupervisor: _vm.ehSupervisor,
          ehAdmin: _vm.ehAdmin,
        );
        if (opcao != null) _abrirDoMais(opcao);
    }
  }

  void _abrirDoMais(OpcaoDoMais opcao) {
    switch (opcao) {
      case OpcaoDoMais.paradas:
        _vm.irPara(AbaDaHome.paradas);
      case OpcaoDoMais.relatorio:
        _vm.irPara(AbaDaHome.relatorio);
      case OpcaoDoMais.equipe:
        _vm.irPara(AbaDaHome.equipe);
      case OpcaoDoMais.registrosDosUsuarios:
        _vm.irPara(AbaDaHome.registrosDosUsuarios);
      case OpcaoDoMais.comoUsar:
        _vm.irPara(AbaDaHome.comoUsar);
      case OpcaoDoMais.atualizacoes:
        _abrirAtualizacoes();
      case OpcaoDoMais.privacidade:
        Rotas.avisoDePrivacidade(context, email: widget.usuario.email);
    }
  }

  void _abrirAtualizacoes() => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AtualizacoesPage()),
      );

  void _aoVoltar() {
    if (_vm.aba == AbaDaHome.registro &&
        _formulario.etapa == EtapaDoRegistro.servico) {
      _formulario.voltar();
    } else {
      _vm.irPara(AbaDaHome.inicio);
    }
  }

  Widget? _telaDaAba(HomeViewModel vm) => switch (vm.aba) {
        AbaDaHome.inicio => InicioPage(
            usuario: widget.usuario,
            ehSupervisor: vm.ehSupervisor,
            ehAdmin: vm.ehAdmin,
            aoNovoRegistro: () => vm.irPara(AbaDaHome.registro),
            aoVerHistorico: () => vm.irPara(AbaDaHome.historico),
            aoVerParadas: () => vm.irPara(AbaDaHome.paradas),
            aoVerRelatorio: () => vm.irPara(AbaDaHome.relatorio),
            aoVerEquipe: () => vm.irPara(AbaDaHome.equipe),
            aoVerRegistrosDosUsuarios: () =>
                vm.irPara(AbaDaHome.registrosDosUsuarios),
            aoVerAtualizacoes: _abrirAtualizacoes,
            aoVerComoUsar: () => vm.irPara(AbaDaHome.comoUsar),
          ),
        AbaDaHome.historico => HistoricoPage(usuario: widget.usuario),
        AbaDaHome.registro => RegistroPage(
            usuario: widget.usuario,
            cameras: widget.cameras,
          ),
        // O mapa fica sempre montado (no Offstage do build).
        AbaDaHome.mapa => null,
        AbaDaHome.paradas => ParalisacoesPage(
            usuario: widget.usuario,
            aoMudar: vm.atualizarParadoAgora,
          ),
        AbaDaHome.relatorio => RelatorioPage(usuario: widget.usuario),
        AbaDaHome.equipe => SupervisorPage(usuario: widget.usuario),
        AbaDaHome.registrosDosUsuarios => const RegistrosDosUsuariosPage(),
        AbaDaHome.comoUsar => TutorialPage(
            nomeUsuario: widget.usuario.nome,
            ehSupervisor: vm.ehSupervisor,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final tela = _telaDaAba(vm);
    // Com o teclado aberto, o botão do meio sairia flutuando sobre ele.
    final tecladoAberto = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: vm.aba == AbaDaHome.inicio,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _aoVoltar();
      },
      child: Scaffold(
        appBar: barraDoTopoDaHome(
          aba: vm.aba,
          titulo: vm.titulo,
          filial: vm.filial,
          usuario: widget.usuario,
          aoSair: widget.aoSair,
        ),
        floatingActionButton: tecladoAberto
            ? null
            : FloatingActionButton(
                tooltip: 'Novo registro',
                onPressed: () => vm.irPara(AbaDaHome.registro),
                child: const Icon(Icons.photo_camera_outlined, size: 28),
              ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BarraDeNavegacao(
          selecionado: _itemDaBarra(vm.aba),
          aoEscolher: _escolherNaBarra,
          alertaNoMais: vm.paradoAgora,
        ),
        // expand: o tamanho do Stack é o da tela toda. Sem isso ele mede pelo
        // mapa escondido (Offstage, tamanho zero) e a aba some.
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Minimapa fora da tela: pré-carrega os tiles para a câmera.
            Positioned(
              left: -300,
              top: -300,
              child: SizedBox(
                width: 256,
                height: 256,
                child: criarWidgetMiniMapa(vm.centroDoMiniMapa),
              ),
            ),
            // Mapa sempre montado: a aba abre sem recarregar.
            Offstage(
              offstage: vm.aba != AbaDaHome.mapa,
              child: const MapPage(),
            ),
            if (tela != null) tela,
          ],
        ),
      ),
    );
  }
}
