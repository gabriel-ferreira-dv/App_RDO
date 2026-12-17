import 'package:flutter/material.dart';

import '../../models/conteudo_do_tutorial.dart';

class CartaoDoPasso extends StatelessWidget {
  final int indice;
  final PassoDoTutorial passo;

  const CartaoDoPasso({super.key, required this.indice, required this.passo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(passo.icone,
              size: 20, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text('${indice + 1}. ${passo.titulo}',
            style: theme.textTheme.bodyLarge
                ?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(passo.resumo, style: theme.textTheme.bodySmall),
        childrenPadding: const EdgeInsets.fromLTRB(60, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final detalhe in passo.detalhes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(
                      child: Text(detalhe, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Um recurso do app, com ícone, nome e o que ele faz.
class RecursoDoApp extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String descricao;

  const RecursoDoApp(this.icone, this.titulo, this.descricao, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text(descricao,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
