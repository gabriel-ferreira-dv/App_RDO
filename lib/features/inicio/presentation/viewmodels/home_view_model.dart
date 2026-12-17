import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../../auth/models/usuario.dart';
import '../../../notificacoes/mensagens_service.dart';
import '../../../privacidade/domain/entities/aviso_de_privacidade.dart';
import '../../../sincronizacao/atualizacao_app_service.dart';
import '../../../sincronizacao/atualizacao_dados_service.dart';
import '../../../supervisor/domain/entities/encarregado_da_equipe.dart';

enum AbaDaHome {
  inicio,
  historico,
  registro,
  mapa,
  paradas,
  relatorio,
  equipe,
  registrosDosUsuarios,
  comoUsar
}

typedef DefinirEquipe = void Function(List<EncarregadoDaEquipe> equipe,
    {required bool ehSupervisor});

// A casca depois do login: a aba aberta, o que o perfil libera e o que roda
// ao abrir. Os avisos que precisam da tela saem dos Futures de [iniciar].
class HomeViewModel extends ChangeNotifier with DescarteSeguro {
  HomeViewModel({
    required this.usuario,
    required String Function() filial,
    required this.baixarVersao,
    required LatLng Function() centroDoMiniMapa,
    required List<Future<void> Function()> aoAbrir,
    required Future<void> Function() sincronizar,
    required Stream<bool> conexao,
    required Future<void> Function() sincronizarObra,
    required Future<void> Function() sincronizarMapas,
    required Future<ResultadoVerificacao> Function() verificarDados,
    required Future<AvisoDePrivacidade?> Function() avisoPendente,
    required Future<AtualizacaoDisponivel?> Function() verificarApp,
    required Future<List<MensagemDoGestor>> Function() mensagensNovas,
    required void Function(MensagemDoGestor mensagem) notificarMensagem,
    required Future<Usuario?> Function() sincronizarPerfil,
    required bool Function() sessaoPrecisaRenovar,
    required Future<List<EncarregadoDaEquipe>> Function(String matricula)
        equipeDe,
    required DefinirEquipe aoMudarEquipe,
    required Future<bool> Function() souAdmin,
    required Future<bool> Function() estaParadoAgora,
  })  : _filial = filial,
        _centroDoMiniMapa = centroDoMiniMapa,
        _aoAbrir = aoAbrir,
        _sincronizar = sincronizar,
        _conexao = conexao,
        _sincronizarObra = sincronizarObra,
        _sincronizarMapas = sincronizarMapas,
        _verificarDados = verificarDados,
        _avisoPendente = avisoPendente,
        _verificarApp = verificarApp,
        _mensagensNovas = mensagensNovas,
        _notificarMensagem = notificarMensagem,
        _sincronizarPerfil = sincronizarPerfil,
        _sessaoPrecisaRenovar = sessaoPrecisaRenovar,
        _equipeDe = equipeDe,
        _aoMudarEquipe = aoMudarEquipe,
        _souAdmin = souAdmin,
        _estaParadoAgora = estaParadoAgora,
        _ehSupervisor = usuario.ehSupervisor;

  final Usuario usuario;
  final String Function() _filial;
  final BaixarVersao baixarVersao;
  final LatLng Function() _centroDoMiniMapa;
  final List<Future<void> Function()> _aoAbrir;
  final Future<void> Function() _sincronizar;
  final Stream<bool> _conexao;
  final Future<void> Function() _sincronizarObra;
  final Future<void> Function() _sincronizarMapas;
  final Future<ResultadoVerificacao> Function() _verificarDados;
  final Future<AvisoDePrivacidade?> Function() _avisoPendente;
  final Future<AtualizacaoDisponivel?> Function() _verificarApp;
  final Future<List<MensagemDoGestor>> Function() _mensagensNovas;
  final void Function(MensagemDoGestor mensagem) _notificarMensagem;
  final Future<Usuario?> Function() _sincronizarPerfil;
  final bool Function() _sessaoPrecisaRenovar;
  final Future<List<EncarregadoDaEquipe>> Function(String matricula) _equipeDe;
  final DefinirEquipe _aoMudarEquipe;
  final Future<bool> Function() _souAdmin;
  final Future<bool> Function() _estaParadoAgora;

  var _aba = AbaDaHome.inicio;
  bool _ehSupervisor;
  bool _ehAdmin = false;
  bool _paradoAgora = false;
  StreamSubscription<bool>? _assinaturaDaConexao;

  // Completam durante a abertura; a tela mostra cada aviso quando chega.
  late final Future<void> obraSincronizada;
  late final Future<ResultadoVerificacao> dadosVerificados;
  late final Future<bool> sessaoExpirada;

  AbaDaHome get aba => _aba;
  bool get ehSupervisor => _ehSupervisor;
  bool get ehAdmin => _ehAdmin;
  bool get paradoAgora => _paradoAgora;
  LatLng get centroDoMiniMapa => _centroDoMiniMapa();
  // Muda quando a config da obra chega do servidor.
  String get filial => _filial();

  String get titulo => switch (_aba) {
        AbaDaHome.inicio => 'RDO cbm',
        AbaDaHome.historico => 'Histórico',
        AbaDaHome.registro => 'Novo registro',
        AbaDaHome.mapa => 'Mapa',
        AbaDaHome.paradas => 'Paradas',
        AbaDaHome.relatorio => 'Relatório do dia',
        AbaDaHome.equipe => 'Equipe',
        AbaDaHome.registrosDosUsuarios => 'Registros dos usuários',
        AbaDaHome.comoUsar => 'Como usar o app',
      };

  void iniciar() {
    for (final rotina in _aoAbrir) {
      unawaited(rotina());
    }
    _sincronizar();
    _assinaturaDaConexao = _conexao.listen((online) {
      if (online) _sincronizar();
    });
    //Config da obra que fica no supabase, para pegar o aviso de privacidade da filial e a versão do app e maps e configuração de trechos e serviços
    obraSincronizada = _sincronizarObra();
    dadosVerificados = Future.wait([obraSincronizada, _sincronizarMapas()])
        .then((_) => _verificarDados());
    sessaoExpirada = _revalidarPerfil();
    _verificarAdmin();
    atualizarParadoAgora();
  }

  void irPara(AbaDaHome aba) {
    mudar(() => _aba = aba);
    atualizarParadoAgora();
  }

  Future<AvisoDePrivacidade?> avisoPendente() => _avisoPendente();

  Future<AtualizacaoDisponivel?> verificarAtualizacaoDoApp() => _verificarApp();

  Future<List<MensagemDoGestor>> mensagensNovas() => _mensagensNovas();

  void notificarMensagem(MensagemDoGestor mensagem) =>
      _notificarMensagem(mensagem);

  Future<void> atualizarParadoAgora() async {
    final parado = await _estaParadoAgora();
    if (parado != _paradoAgora) mudar(() => _paradoAgora = parado);
  }

  // true quando a sessão expirou no servidor e a tela deve avisar.
  Future<bool> _revalidarPerfil() async {
    final perfil = await _sincronizarPerfil();
    if (descartado || perfil == null) return false;

    // Sessão expirada no servidor: o perfil fica congelado até novo login,
    // então avisa (senão uma promoção a supervisor nunca apareceria).
    if (_sessaoPrecisaRenovar()) return true;

    if (perfil.ehSupervisor != _ehSupervisor) {
      mudar(() {
        _ehSupervisor = perfil.ehSupervisor;
        // Perfil revogado com a Equipe aberta: volta para o Início.
        if (!_ehSupervisor && _aba == AbaDaHome.equipe) {
          _aba = AbaDaHome.inicio;
        }
      });
    }
    final equipe = perfil.ehSupervisor
        ? await _equipeDe(perfil.matricula)
        : <EncarregadoDaEquipe>[];
    if (descartado) return false;
    _aoMudarEquipe(equipe, ehSupervisor: perfil.ehSupervisor);
    return false;
  }

  Future<void> _verificarAdmin() async {
    final admin = await _souAdmin();
    if (admin == _ehAdmin) return;
    mudar(() {
      _ehAdmin = admin;
      // Deixou de ser admin com a tela aberta: volta para o Início.
      if (!admin && _aba == AbaDaHome.registrosDosUsuarios) {
        _aba = AbaDaHome.inicio;
      }
    });
  }

  @override
  void dispose() {
    _assinaturaDaConexao?.cancel();
    super.dispose();
  }
}
