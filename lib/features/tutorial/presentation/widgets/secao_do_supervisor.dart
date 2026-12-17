import 'package:flutter/material.dart';

import '../../models/conteudo_do_tutorial.dart';
import 'cartao_do_passo.dart';

// Só para supervisor: o que o perfil acrescenta e onde ele para.
class SecaoDoSupervisor extends StatelessWidget {
  const SecaoDoSupervisor({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.supervisor_account,
                      color: theme.colorScheme.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Text(
                    'Você é supervisor',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Além de registrar a atividade para o encarregado de sua equipe, você acompanha a '
                'produção da sua equipe e fecha o relatório de todos de uma vez '
                '— sem precisar pedir o RDO de cada um.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final (i, passo) in passosDoSupervisor.indexed)
          CartaoDoPasso(indice: i, passo: passo),
        const SizedBox(height: 8),
        Text('O que o perfil permite',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        for (final (permitido, texto) in limitesDoSupervisor)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  permitido ? Icons.check_circle_outline : Icons.block,
                  size: 18,
                  color: permitido
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(texto, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
