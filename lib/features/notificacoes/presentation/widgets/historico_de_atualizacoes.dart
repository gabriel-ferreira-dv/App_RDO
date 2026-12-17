import 'package:flutter/material.dart';

import '../../../../core/theme/cores_app.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../avisos_service.dart';

// Mapas e dados já baixados neste aparelho; null enquanto carrega.
class HistoricoDeAtualizacoes extends StatelessWidget {
  final List<Aviso>? avisos;

  const HistoricoDeAtualizacoes({super.key, required this.avisos});

  IconData _iconePara(Aviso aviso) =>
      aviso.titulo.toLowerCase().contains('mapa')
          ? Icons.map_outlined
          : Icons.table_chart_outlined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cores = CoresDaObra.de(context);
    final avisos = this.avisos;
    if (avisos == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (avisos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Nenhuma atualização recebida ainda',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final aviso in avisos)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cores.destaque.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_iconePara(aviso), color: cores.naDestaque),
              ),
              title: Text(
                aviso.titulo,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(aviso.corpo),
                  const SizedBox(height: 2),
                  Text(
                    formatarDataHora(aviso.criadoEm),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
