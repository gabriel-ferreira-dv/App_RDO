import 'package:flutter/material.dart';

import '../../models/conteudo_do_tutorial.dart';

// As telas da demonstração, uma por página, com os pontos embaixo.
class CarrosselDeDemos extends StatefulWidget {
  const CarrosselDeDemos({super.key});

  @override
  State<CarrosselDeDemos> createState() => _CarrosselDeDemosState();
}

class _CarrosselDeDemosState extends State<CarrosselDeDemos> {
  final _paginas = PageController();
  int _demoAtual = 0;

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(
          height: 250,
          child: PageView.builder(
            controller: _paginas,
            itemCount: demosDeTela.length,
            onPageChanged: (i) => setState(() => _demoAtual = i),
            itemBuilder: (_, i) => _telaDemo(theme, demosDeTela[i]),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < demosDeTela.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _demoAtual ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _demoAtual
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _telaDemo(ThemeData theme, DemoDeTela demo) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(demo.titulo,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text(demo.legenda,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const Divider(height: 18),
            for (final linha in demo.linhas)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 92,
                      child: Text(linha.rotulo,
                          style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ),
                    Expanded(
                      child: Text(
                        linha.valor,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: linha.destaque
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color:
                              linha.destaque ? theme.colorScheme.primary : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
