import 'package:flutter/foundation.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../sincronizacao_service.dart';

// O que está esperando para subir, o último envio e o último erro.
class EstadoDoEnvioViewModel extends ChangeNotifier with DescarteSeguro {
  EstadoDoEnvioViewModel({
    required ValueListenable<EstadoDoEnvio> estado,
    required Future<String> Function() idDoAparelho,
    required Future<void> Function() atualizarPendentes,
    required Future<ResultadoSincronizacao> Function() sincronizar,
  })  : _estado = estado,
        _idDoAparelho = idDoAparelho,
        _atualizarPendentes = atualizarPendentes,
        _sincronizar = sincronizar {
    _estado.addListener(notifyListeners);
  }

  final ValueListenable<EstadoDoEnvio> _estado;
  final Future<String> Function() _idDoAparelho;
  final Future<void> Function() _atualizarPendentes;
  final Future<ResultadoSincronizacao> Function() _sincronizar;

  String _aparelho = '';

  EstadoDoEnvio get estado => _estado.value;

  // O suporte acha as linhas deste celular no Supabase por aqui.
  String get aparelho => _aparelho;

  Future<void> carregar() async {
    // Antes da primeira rodada o estado não tem as contagens.
    if (estado.pendentes == null) _atualizarPendentes();
    final id = await _idDoAparelho();
    mudar(() => _aparelho = id);
  }

  // O texto do aviso depois do "Enviar agora".
  Future<String> enviarAgora() async {
    final resultado = await _sincronizar();
    final enviados = resultado.registrosEnviados + resultado.fotosEnviadas;
    return resultado.erro ??
        (enviados == 0
            ? 'Nada pendente: tudo já está no servidor'
            : 'Enviados: ${resultado.registrosEnviados} registro(s) e '
                '${resultado.fotosEnviadas} foto(s)');
  }

  @override
  void dispose() {
    _estado.removeListener(notifyListeners);
    super.dispose();
  }
}
