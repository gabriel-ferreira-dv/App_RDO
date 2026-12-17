import 'package:flutter/material.dart';

import '../../domain/entities/funcao_equipe.dart';
import '../../models/catalogos_do_rdo.dart';
import 'grade_de_quantidades.dart';

// Equipe do apontamento (precisa de internet) ou digitada (offline).
class EquipeDoRdo extends StatelessWidget {
  final bool manual;
  final List<FuncaoEquipe>? doApontamento;
  final bool buscando;
  final ValueChanged<bool> aoMudarOrigem;
  final VoidCallback aoBuscar;
  final String Function(String funcao) quantidade;
  final void Function(String funcao, String texto) aoMudarQuantidade;

  const EquipeDoRdo({
    super.key,
    required this.manual,
    required this.doApontamento,
    required this.buscando,
    required this.aoMudarOrigem,
    required this.aoBuscar,
    required this.quantidade,
    required this.aoMudarQuantidade,
  });

  Widget get _progresso => const SizedBox(
      width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2));

  @override
  Widget build(BuildContext context) {
    final doApontamento = this.doApontamento;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Equipe',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              label: Text('Do apontamento', style: TextStyle(fontSize: 12)),
              icon: Icon(Icons.cloud_download_outlined, size: 16),
            ),
            ButtonSegment(
              value: true,
              label: Text('Manual', style: TextStyle(fontSize: 12)),
              icon: Icon(Icons.edit_outlined, size: 16),
            ),
          ],
          selected: {manual},
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          onSelectionChanged: (s) => aoMudarOrigem(s.first),
        ),
        const SizedBox(height: 8),
        if (manual)
          GradeDeQuantidades(
            catalogo: funcoesDaEquipe,
            quantidade: quantidade,
            aoMudar: aoMudarQuantidade,
          )
        else if (doApontamento == null) ...[
          const Text(
            'Traz a equipe do apontamento do dia, já contada por função.',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: buscando ? null : aoBuscar,
            icon: buscando ? _progresso : const Icon(Icons.groups, size: 18),
            label: Text(
              buscando ? 'Buscando…' : 'Buscar equipe do dia',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ] else ...[
          for (final f in doApontamento)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('${f.quantidade}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: Text(f.funcao, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: buscando ? null : aoBuscar,
              icon: buscando ? _progresso : const Icon(Icons.refresh, size: 16),
              label: Text(buscando ? 'Buscando…' : 'Atualizar equipe',
                  style: const TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
          ),
        ],
      ],
    );
  }
}
