import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../../sincronizacao/atualizacao_app_service.dart';
import '../../../sincronizacao/atualizacao_dados_service.dart';
import '../../avisos_service.dart';

typedef BaixarMapa = Future<String?> Function(
    String nome, void Function(double progresso) aoProgredir);

// Dados e mapas novos no servidor, versão nova do app e o histórico do que já
// foi baixado.
class AtualizacoesViewModel extends ChangeNotifier with DescarteSeguro {
  AtualizacoesViewModel({
    required Future<List<Aviso>> Function() listarAvisos,
    required Future<ResultadoVerificacao> Function() verificarDados,
    required Future<AtualizacaoDisponivel?> Function() verificarApp,
    required Future<String> Function() versaoInstalada,
    required BaixarMapa baixarMapa,
    required bool Function(String nome) mapaBaixado,
    required this.baixarVersao,
  })  : _listarAvisos = listarAvisos,
        _verificarDados = verificarDados,
        _verificarApp = verificarApp,
        _lerVersaoInstalada = versaoInstalada,
        _baixarMapa = baixarMapa,
        _mapaBaixado = mapaBaixado;

  final Future<List<Aviso>> Function() _listarAvisos;
  final Future<ResultadoVerificacao> Function() _verificarDados;
  final Future<AtualizacaoDisponivel?> Function() _verificarApp;
  final Future<String> Function() _lerVersaoInstalada;
  final BaixarMapa _baixarMapa;
  final bool Function(String nome) _mapaBaixado;
  final BaixarVersao baixarVersao;

  List<Aviso>? _avisos;
  List<String> _mapasDisponiveis = const [];
  AtualizacaoDisponivel? _atualizacaoApp;
  String? _versaoInstalada;
  bool _buscando = false;
  String? _status;
  int _leituraDosAvisos = 0;

  // null enquanto o histórico carrega.
  List<Aviso>? get avisos => _avisos;
  List<String> get mapasDisponiveis => _mapasDisponiveis;
  AtualizacaoDisponivel? get atualizacaoApp => _atualizacaoApp;
  // Mostrada no rodapé, para o suporte.
  String? get versaoInstalada => _versaoInstalada;
  bool get buscando => _buscando;
  String? get status => _status;

  bool mapaBaixado(String nome) => _mapaBaixado(nome);

  // Busca automática ao abrir a tela — o botão fica para re-verificar.
  Future<void> carregar() async {
    await Future.wait([_lerAvisos(), buscar()]);
  }

  Future<void> buscar() async {
    mudar(() {
      _buscando = true;
      _status = null;
    });
    final resultado = await _verificarDados();
    final atualizacaoApp = await _verificarApp();
    final versaoInstalada = await _lerVersaoInstalada();
    mudar(() {
      _buscando = false;
      _mapasDisponiveis = List.of(resultado.overlaysNovos);
      _atualizacaoApp = atualizacaoApp;
      _versaoInstalada = versaoInstalada;
      _status = _resumir(resultado, atualizacaoApp);
    });
    unawaited(_lerAvisos());
  }

  // null quando baixou; senão, o erro.
  Future<String?> baixarMapa(
      String nome, void Function(double progresso) aoProgredir) async {
    final erro = await _baixarMapa(nome, aoProgredir);
    if (erro == null) {
      mudar(() => _mapasDisponiveis = [
            for (final m in _mapasDisponiveis)
              if (m != nome) m
          ]);
    }
    unawaited(_lerAvisos());
    return erro;
  }

  String _resumir(ResultadoVerificacao r, AtualizacaoDisponivel? app) {
    if (r.erro != null) return r.erro!;
    if (r.csvsAtualizados.isNotEmpty) {
      return 'Dados atualizados: ${r.csvsAtualizados.join(', ')}';
    }
    if (r.overlaysNovos.isEmpty && app == null) {
      return 'Tudo atualizado — nada novo no servidor';
    }
    return 'Há atualização disponível para baixar';
  }

  // Leituras podem se cruzar; vale a mais nova.
  Future<void> _lerAvisos() async {
    final leitura = ++_leituraDosAvisos;
    final avisos = await _listarAvisos();
    if (leitura == _leituraDosAvisos) mudar(() => _avisos = avisos);
  }
}
