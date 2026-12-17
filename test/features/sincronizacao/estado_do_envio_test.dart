import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/features/sincronizacao/presentation/viewmodels/estado_do_envio_view_model.dart';
import 'package:namer_app/features/sincronizacao/sincronizacao_service.dart';

EstadoDoEnvioViewModel _vm(ResultadoSincronizacao resultado) =>
    EstadoDoEnvioViewModel(
      estado: ValueNotifier(const EstadoDoEnvio()),
      idDoAparelho: () async => 'a1b2',
      atualizarPendentes: () async {},
      sincronizar: () async => resultado,
    );

void main() {
  test('mostra o id do aparelho para o suporte', () async {
    final vm = _vm(
        const ResultadoSincronizacao(registrosEnviados: 0, fotosEnviadas: 0));
    await vm.carregar();
    expect(vm.aparelho, 'a1b2');
  });

  test('o aviso do "Enviar agora" diz o que subiu', () async {
    expect(
        await _vm(const ResultadoSincronizacao(
                registrosEnviados: 0, fotosEnviadas: 0))
            .enviarAgora(),
        'Nada pendente: tudo já está no servidor');
    expect(
        await _vm(const ResultadoSincronizacao(
                registrosEnviados: 2, fotosEnviadas: 5))
            .enviarAgora(),
        'Enviados: 2 registro(s) e 5 foto(s)');
    expect(
        await _vm(const ResultadoSincronizacao(
                registrosEnviados: 1, fotosEnviadas: 0, erro: 'Sem internet'))
            .enviarAgora(),
        'Sem internet');
  });
}
