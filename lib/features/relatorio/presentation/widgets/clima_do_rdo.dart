import 'package:flutter/material.dart';

import '../../clima_service.dart';
import '../../models/relatorio_diario_info.dart';

// Clima por período; tocar de novo no chip limpa.
class ClimaDoRdo extends StatelessWidget {
  final Map<String, String?> escolhido;
  final Map<String, ClimaDoPeriodo>? sugestao;
  final bool buscando;
  final VoidCallback aoSugerir;
  final void Function(String periodo, String? condicao) aoEscolher;

  const ClimaDoRdo({
    super.key,
    required this.escolhido,
    required this.sugestao,
    required this.buscando,
    required this.aoSugerir,
    required this.aoEscolher,
  });

  @override
  Widget build(BuildContext context) {
    final sugestao = this.sugestao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Condições climáticas',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
            TextButton.icon(
              onPressed: buscando ? null : aoSugerir,
              icon: buscando
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.cloud_sync_outlined, size: 18),
              label: Text(buscando ? 'Buscando…' : 'Sugerir pelo tempo',
                  style: const TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final periodo in periodosClima)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(periodo, style: const TextStyle(fontSize: 12)),
                      // Chuva estimada: ajuda a decidir entre Chuvoso e Impraticável.
                      if ((sugestao?[periodo]?.chuvaMm ?? 0) > 0)
                        Text(
                          '${sugestao![periodo]!.chuvaMm.toStringAsFixed(1).replaceAll('.', ',')} mm',
                          style: TextStyle(
                              fontSize: 10,
                              color: Theme.of(context).colorScheme.primary),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    children: [
                      for (final condicao in condicoesClima)
                        ChoiceChip(
                          label: Text(condicao,
                              style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          selected: escolhido[periodo] == condicao,
                          onSelected: (sel) =>
                              aoEscolher(periodo, sel ? condicao : null),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (sugestao != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Sugerido pelo tempo da região. Confira: se não deu para '
              'trabalhar, marque "Impraticável".',
              style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
