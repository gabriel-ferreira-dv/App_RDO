import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../core/obra/obra_atual.dart';
import '../../../mapa/domain/regras/mapas_da_obra.dart';
import '../../../sincronizacao/presentation/widgets/atualizacao_app_dialogo.dart';
import '../../../sincronizacao/presentation/widgets/estado_do_envio.dart';
import '../viewmodels/atualizacoes_view_model.dart';
import '../widgets/cartao_para_baixar.dart';
import '../widgets/historico_de_atualizacoes.dart';

// Atualizações: o envio para o servidor, novidades, mapas e o histórico.
class AtualizacoesPage extends StatelessWidget {
  const AtualizacoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().atualizacoes()..carregar(),
      child: const AtualizacoesView(),
    );
  }
}

class AtualizacoesView extends StatelessWidget {
  const AtualizacoesView({super.key});

  Future<void> _baixarMapa(BuildContext context, String nome) async {
    final vm = context.read<AtualizacoesViewModel>();
    final rotulo = context.read<ObraAtual>().config.rotuloDoMapa(nome);
    final progresso = ValueNotifier<double>(0);
    // Diálogo de progresso não-fechável enquanto baixa/instala.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Baixando $rotulo…'),
        content: ValueListenableBuilder<double>(
          valueListenable: progresso,
          builder: (context, valor, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: valor > 0 ? valor : null),
              const SizedBox(height: 12),
              Text(valor >= 1
                  ? 'Instalando…'
                  : '${(valor * 100).toStringAsFixed(0)}%'),
            ],
          ),
        ),
      ),
    );

    final erro = await vm.baixarMapa(nome, (p) => progresso.value = p);
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        erro ?? '$rotulo atualizado! Feche e abra o app para aplicar.',
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final obra = context.watch<ObraAtual>().config;
    final vm = context.watch<AtualizacoesViewModel>();
    final atualizacaoApp = vm.atualizacaoApp;
    final versaoInstalada = vm.versaoInstalada;
    return Scaffold(
      appBar: AppBar(title: const Text('Atualizações')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // ── Buscar ────────────────────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      vm.status ??
                          'Verifique se há mapas e dados novos no servidor',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonalIcon(
                    onPressed: vm.buscando ? null : vm.buscar,
                    icon: vm.buscando
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: const Text('Buscar'),
                  ),
                ],
              ),
            ),
          ),

          // ── Envio para o servidor (o que falta subir e por quê) ──────────
          const EstadoDoEnvioCard(),

          // ── Versão nova do app ────────────────────────────────────────────
          if (atualizacaoApp != null)
            CartaoParaBaixar(
              icone: Icons.system_update,
              titulo: 'Nova versão do app: ${atualizacaoApp.versao.rotulo}',
              detalhe: versaoInstalada == null
                  ? null
                  : 'Instalada: $versaoInstalada',
              acao: 'Atualizar',
              aoTocar: () => oferecerAtualizacaoDoApp(
                context,
                atualizacaoApp,
                baixar: vm.baixarVersao,
              ),
            ),

          // ── Mapas disponíveis para baixar ─────────────────────────────────
          for (final nome in vm.mapasDisponiveis)
            CartaoParaBaixar(
              icone: Icons.map_outlined,
              titulo: '${obra.rotuloDoMapa(nome)} — '
                  '${vm.mapaBaixado(nome) ? 'nova versão' : 'ainda não baixado'}',
              detalhe: 'Download grande use Wi-Fi',
              acao: 'Baixar',
              aoTocar: () => _baixarMapa(context, nome),
            ),

          // ── Histórico ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Text(
              'Histórico de atualizações',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          HistoricoDeAtualizacoes(avisos: vm.avisos),
          if (versaoInstalada != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  'Versão do app: $versaoInstalada',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
