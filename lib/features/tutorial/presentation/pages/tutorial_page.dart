import 'package:flutter/material.dart';

import '../../models/conteudo_do_tutorial.dart';
import '../widgets/carrossel_de_demos.dart';
import '../widgets/cartao_do_passo.dart';
import '../widgets/secao_do_supervisor.dart';

// Tela inicial: passo a passo e demonstração das telas.
class TutorialPage extends StatelessWidget {
  final String nomeUsuario;

  // Mostra a seção de supervisor.
  final bool ehSupervisor;

  const TutorialPage({
    super.key,
    required this.nomeUsuario,
    this.ehSupervisor = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primeiroNome = nomeUsuario.trim().split(' ').first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          primeiroNome.isEmpty ? 'Bem-vindo' : 'Olá, $primeiroNome',
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Uma abordagem rapida de como utilizar o app, '
          'fazendo o registro de serviços, tirando fotos e gerando o RDO.'
          ' O app é simples e intuitivo.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Text(
          'Uma aba que pode ser bastante útil é a do\'Mapa\', que pode ser utilizada para se localizar melhor na obra e saber seu local exato no trecho.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _titulo(theme, 'Demonstração'),
        const SizedBox(height: 8),
        const CarrosselDeDemos(),
        const SizedBox(height: 24),
        _titulo(theme, 'Passo a passo'),
        const SizedBox(height: 4),
        Text(
          'Toque em cada passo para ver os detalhes.',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        for (final (i, passo) in passosDoTutorial.indexed)
          CartaoDoPasso(indice: i, passo: passo),
        if (ehSupervisor) ...[
          const SizedBox(height: 24),
          const SecaoDoSupervisor(),
        ],
        const SizedBox(height: 24),
        _titulo(theme, 'Também no app'),
        const SizedBox(height: 8),
        RecursoDoApp(
            Icons.map_outlined,
            'Mapa do projeto',
            'O desenho do CAD sobre o satélite, com sua posição em tempo real. '
                'Funciona offline e mede distâncias e áreas na tela.'),
        RecursoDoApp(
            Icons.signpost_outlined,
            'Ir para uma estaca',
            'No mapa, escolha trecho, KM e estaca: o app traça a direção e '
                'mostra a distância até lá.'),
        RecursoDoApp(
            Icons.history,
            'Histórico',
            'Tudo que você registrou, do mais recente para o mais antigo, com a '
                'miniatura das fotos e se cada registro já subiu.'),
        RecursoDoApp(
            Icons.system_update_alt,
            'Atualizações',
            'Quando o projeto muda, o app baixa os mapas e as tabelas novas '
                'sem precisar reinstalar.'),
      ],
    );
  }

  Widget _titulo(ThemeData theme, String texto) => Text(
        texto,
        style:
            theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      );
}
