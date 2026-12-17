import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../core/extensions/data_hora_extensions.dart';
import '../../../auth/models/usuario.dart';
import '../../../supervisor/presentation/pages/mapa_avanco_page.dart';
import '../viewmodels/relatorio_view_model.dart';
import 'relatorio_form_page.dart';

class RelatorioPage extends StatelessWidget {
  final Usuario usuario;

  const RelatorioPage({super.key, required this.usuario});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().relatorio(usuario),
      child: RelatorioView(usuario: usuario),
    );
  }
}

class RelatorioView extends StatelessWidget {
  final Usuario usuario;

  const RelatorioView({super.key, required this.usuario});

  Future<void> _selecionarData(BuildContext context) async {
    final vm = context.read<RelatorioViewModel>();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: vm.dia,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (escolhida != null) vm.escolherDia(escolhida);
  }

  Future<void> _gerarRelatorio(BuildContext context) async {
    final vm = context.read<RelatorioViewModel>();
    final temOQueRelatar = await vm.conferirDia();
    if (!context.mounted) return;
    if (!temOQueRelatar) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Nenhuma foto nem paralisação encontrada para o '
                'dia selecionado')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RelatorioFormPage(usuario: usuario, dia: vm.dia),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RelatorioViewModel>();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.picture_as_pdf_outlined, size: 64),
            const SizedBox(height: 16),
            const Text('Gerar relatório em PDF',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: vm.verificando ? null : () => _selecionarData(context),
              icon: const Icon(Icons.calendar_today),
              label: Text(vm.dia.dataCurta),
            ),
            if (vm.noturno)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Turno da noite: o que foi registrado até as 11:59 conta '
                  'para o dia anterior.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 24),
            // O mesmo mapa entra no PDF.
            OutlinedButton.icon(
              onPressed: vm.verificando
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => MapaAvancoPage.doEncarregado(
                          usuario: usuario,
                          dia: vm.dia,
                        ),
                      )),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Ver mapa do dia'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: vm.verificando ? null : () => _gerarRelatorio(context),
              icon: vm.verificando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf),
              label:
                  Text(vm.verificando ? 'Verificando...' : 'Gerar relatório'),
            ),
          ],
        ),
      ),
    );
  }
}
