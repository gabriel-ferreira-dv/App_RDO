import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../core/extensions/hora_do_dia_extensions.dart';
import '../../../auth/models/usuario.dart';
import '../../../paralisacao/presentation/widgets/paralisacoes_do_dia.dart';
import '../../models/catalogos_do_rdo.dart';
import '../viewmodels/relatorio_form_view_model.dart';
import '../widgets/clima_do_rdo.dart';
import '../widgets/equipe_do_rdo.dart';
import '../widgets/grade_de_quantidades.dart';
import 'relatorio_pdf_preview_page.dart';

class RelatorioFormPage extends StatelessWidget {
  final Usuario usuario;
  final DateTime dia;

  const RelatorioFormPage(
      {super.key, required this.usuario, required this.dia});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().relatorioForm(usuario, dia)
            ..carregar(),
      child: RelatorioFormView(usuario: usuario),
    );
  }
}

class RelatorioFormView extends StatelessWidget {
  final Usuario usuario;

  const RelatorioFormView({super.key, required this.usuario});

  Future<void> _sugerirClima(BuildContext context) async {
    final aviso = await context.read<RelatorioFormViewModel>().sugerirClima();
    if (aviso == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(aviso)));
  }

  Future<void> _buscarEquipe(BuildContext context) async {
    final aviso = await context
        .read<RelatorioFormViewModel>()
        .buscarEquipeDoApontamento();
    if (aviso == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      duration: aviso.duracao,
      content: Text(aviso.texto),
    ));
  }

  Future<void> _escolherHorario(BuildContext context,
      {required bool inicio}) async {
    final vm = context.read<RelatorioFormViewModel>();
    final escolhido = await showTimePicker(
      context: context,
      initialTime: inicio ? vm.horarioInicio : vm.horarioFim,
    );
    if (escolhido != null) vm.escolherHorario(escolhido, inicio: inicio);
  }

  Future<void> _gerarPdf(BuildContext context) async {
    final vm = context.read<RelatorioFormViewModel>();
    final info = await vm.salvar();
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RelatorioPdfPreviewPage(
          dia: vm.dia,
          gerar: () => vm.pdf(info),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RelatorioFormViewModel>();
    if (vm.carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Informações do relatório')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Encarregado: ${vm.encarregado}',
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: vm.ddsTema,
            onChanged: vm.mudarDdsTema,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'DDS/Ordem Unida - Tema',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _escolherHorario(context, inicio: true),
                  icon: const Icon(Icons.schedule),
                  label: Text('Início: ${vm.horarioInicio.horaCurta}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _escolherHorario(context, inicio: false),
                  icon: const Icon(Icons.schedule),
                  label: Text('Término: ${vm.horarioFim.horaCurta}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClimaDoRdo(
            escolhido: vm.clima,
            sugestao: vm.sugestaoClima,
            buscando: vm.buscandoClima,
            aoSugerir: () => _sugerirClima(context),
            aoEscolher: vm.escolherClima,
          ),
          const SizedBox(height: 16),
          // Lança ou corrige as paralisações deste dia antes de gerar.
          ParalisacoesDoDia(usuario: usuario, dia: vm.dia),
          const SizedBox(height: 16),
          // Equipe na largura toda: os nomes de função são longos.
          EquipeDoRdo(
            manual: vm.equipeManual,
            doApontamento: vm.equipeDoApontamento,
            buscando: vm.buscandoEquipe,
            aoMudarOrigem: vm.usarEquipeManual,
            aoBuscar: () => _buscarEquipe(context),
            quantidade: vm.quantidadeNaEquipe,
            aoMudarQuantidade: vm.mudarQuantidadeNaEquipe,
          ),
          const SizedBox(height: 16),
          CatalogoDeQuantidades(
            titulo: 'Máquinas e Equipamentos',
            catalogo: tiposDeMaquinas,
            quantidade: vm.quantidadeDeMaquinas,
            aoMudar: vm.mudarQuantidadeDeMaquinas,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: vm.salvando ? null : () => _gerarPdf(context),
            icon: vm.salvando
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf),
            label: Text(vm.salvando ? 'Gerando...' : 'Gerar PDF'),
          ),
        ],
      ),
    );
  }
}
