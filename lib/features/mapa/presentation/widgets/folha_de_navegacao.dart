import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../domain/entities/estaca_navegavel.dart';
import '../viewmodels/escolha_de_estaca_view_model.dart';

// Abre a folha "Ir para uma estaca"; devolve a estaca escolhida.
Future<EstacaNavegavel?> escolherEstacaParaNavegar(
  BuildContext context, {
  EstacaNavegavel? destinoAtual,
}) =>
    showModalBottomSheet<EstacaNavegavel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FolhaDeNavegacao(destinoAtual: destinoAtual),
    );

// Trecho → KM → estaca. A folha cria o ViewModel uma vez só, no
// ChangeNotifierProvider: o builder da folha roda de novo a cada arrasto, e
// um ViewModel novo trocaria o que está em uso, sem dados.
class FolhaDeNavegacao extends StatelessWidget {
  // Reabre no trecho e KM deste destino.
  final EstacaNavegavel? destinoAtual;

  const FolhaDeNavegacao({super.key, this.destinoAtual});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().escolhaDeEstaca(destinoAtual)
            ..carregar(),
      child: const FolhaDeNavegacaoView(),
    );
  }
}

class FolhaDeNavegacaoView extends StatelessWidget {
  const FolhaDeNavegacaoView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<EscolhaDeEstacaViewModel>();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Ir para uma estaca', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            if (vm.carregando)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (vm.semEstacas)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Nenhuma estaca com coordenada e KM cadastrados — '
                  'verifique os arquivos do projeto na tela de Atualizações.',
                ),
              )
            else
              ..._escolhas(context, theme, vm),
          ],
        ),
      ),
    );
  }

  List<Widget> _escolhas(
          BuildContext context, ThemeData theme, EscolhaDeEstacaViewModel vm) =>
      [
        DropdownButtonFormField<String>(
          // Recria quando o trecho do destino atual chega.
          key: ValueKey('trecho_${vm.trecho}'),
          initialValue: vm.trecho,
          decoration: const InputDecoration(
            labelText: 'Trecho',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final t in vm.trechos)
              DropdownMenuItem(value: t, child: Text(t)),
          ],
          onChanged: (t) => t == null ? null : vm.escolherTrecho(t),
        ),
        const SizedBox(height: 12),
        if (!vm.semKm) ...[
          DropdownButtonFormField<String>(
            // Recria ao trocar o trecho, para o KM antigo sair.
            key: ValueKey('km_${vm.trecho}'),
            initialValue: vm.km,
            decoration: const InputDecoration(
              labelText: 'KM',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final km in vm.kms)
                DropdownMenuItem(value: km, child: Text('KM $km')),
            ],
            onChanged: vm.trecho == null
                ? null
                : (km) => km == null ? null : vm.escolherKm(km),
          ),
          const SizedBox(height: 12),
        ],
        if (vm.km != null) ...[
          Text('Estaca', style: theme.textTheme.labelLarge),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: vm.estacas.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: vm.estacas.length,
                    itemBuilder: (_, i) {
                      final estaca = vm.estacas[i];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.place_outlined),
                        title: Text(estaca.descricao),
                        onTap: () => Navigator.of(context).pop(estaca),
                      );
                    },
                  ),
          ),
        ],
      ];
}
