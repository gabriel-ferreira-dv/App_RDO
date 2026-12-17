import 'package:flutter/material.dart';

// Algo novo no servidor esperando o usuário: versão do app ou mapa.
class CartaoParaBaixar extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? detalhe;
  final String acao;
  final VoidCallback aoTocar;

  const CartaoParaBaixar({
    super.key,
    required this.icone,
    required this.titulo,
    this.detalhe,
    required this.acao,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cor = theme.colorScheme.onPrimaryContainer;
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icone, color: cor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cor,
                    ),
                  ),
                  if (detalhe != null)
                    Text(
                      detalhe!,
                      style: theme.textTheme.bodySmall?.copyWith(color: cor),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: aoTocar, child: Text(acao)),
          ],
        ),
      ),
    );
  }
}
