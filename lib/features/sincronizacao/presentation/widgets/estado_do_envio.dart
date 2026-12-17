import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../situacao_do_envio.dart';
import '../viewmodels/estado_do_envio_view_model.dart';

// O que está esperando para subir, quando foi o último envio e o último
// erro. Serve para descobrir, no próprio celular, por que uma foto não chegou.
class EstadoDoEnvioCard extends StatelessWidget {
  const EstadoDoEnvioCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().estadoDoEnvio()..carregar(),
      child: const EstadoDoEnvioView(),
    );
  }
}

class EstadoDoEnvioView extends StatelessWidget {
  const EstadoDoEnvioView({super.key});

  Future<void> _enviarAgora(BuildContext context) async {
    final aviso = await context.read<EstadoDoEnvioViewModel>().enviarAgora();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(aviso)));
  }

  String _hora(DateTime d) => quandoFoi(d, DateTime.now());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<EstadoDoEnvioViewModel>();
    final estado = vm.estado;
    final p = estado.pendentes;
    final total = p == null ? 0 : p.registros + p.fotos + p.paralisacoes;
    final comErro = estado.ultimoErro != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  comErro
                      ? Icons.cloud_off
                      : total == 0
                          ? Icons.cloud_done
                          : Icons.cloud_upload_outlined,
                  color: comErro
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Envio para o servidor',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                FilledButton.tonalIcon(
                  onPressed:
                      estado.enviando ? null : () => _enviarAgora(context),
                  icon: estado.enviando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.upload),
                  label: Text(estado.enviando ? 'Enviando…' : 'Enviar agora'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              p == null
                  ? 'Contando o que falta enviar…'
                  : total == 0
                      ? 'Tudo enviado: nada esperando no aparelho.'
                      : 'Esperando envio: ${p.registros} registro(s), '
                          '${p.fotos} foto(s)'
                          '${p.paralisacoes > 0 ? ', ${p.paralisacoes} paralisação(ões)' : ''}.',
              style: theme.textTheme.bodyMedium,
            ),
            if (estado.ultimaRodadaCompleta != null)
              Text(
                  'Último envio completo: ${_hora(estado.ultimaRodadaCompleta!)}',
                  style: theme.textTheme.bodySmall),
            if (comErro) ...[
              const SizedBox(height: 6),
              Text(
                'Último erro (${_hora(estado.quandoErro!)}): ${estado.ultimoErro}',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            if (vm.aparelho.isNotEmpty) ...[
              const SizedBox(height: 6),
              SelectableText('Aparelho: ${vm.aparelho}',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }
}
