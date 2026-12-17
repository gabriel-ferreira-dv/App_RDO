import 'package:flutter/foundation.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../../sincronizacao/sincronizacao_service.dart';
import '../../inicio_service.dart';

// Aba Início: o resumo do dia e o envio, que muda sozinho em segundo plano.
class InicioViewModel extends ChangeNotifier with DescarteSeguro {
  InicioViewModel({
    required Future<ResumoDoDia> Function() resumoDoDia,
    required ValueListenable<EstadoDoEnvio> envio,
    required Future<void> Function() atualizarPendentes,
    required Future<void> Function() sincronizar,
  })  : _resumoDoDia = resumoDoDia,
        _envio = envio,
        _atualizarPendentes = atualizarPendentes,
        _sincronizar = sincronizar {
    _envio.addListener(notifyListeners);
  }

  final Future<ResumoDoDia> Function() _resumoDoDia;
  final ValueListenable<EstadoDoEnvio> _envio;
  final Future<void> Function() _atualizarPendentes;
  final Future<void> Function() _sincronizar;

  ResumoDoDia _resumo = const ResumoDoDia();

  ResumoDoDia get resumo => _resumo;
  EstadoDoEnvio get envio => _envio.value;

  Future<void> carregar() async {
    // Antes da primeira rodada o estado não tem as contagens.
    if (envio.pendentes == null) _atualizarPendentes();
    await _carregarResumo();
  }

  // Puxar para baixo: relê o dia e tenta enviar o que falta.
  Future<void> atualizar() async {
    await Future.wait([_carregarResumo(), _sincronizar()]);
  }

  Future<void> _carregarResumo() async {
    final resumo = await _resumoDoDia();
    mudar(() => _resumo = resumo);
  }

  @override
  void dispose() {
    _envio.removeListener(notifyListeners);
    super.dispose();
  }
}
