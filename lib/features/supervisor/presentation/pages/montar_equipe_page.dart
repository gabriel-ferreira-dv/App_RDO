import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../core/theme/cores_app.dart';
import '../../domain/entities/encarregado_da_equipe.dart';
import '../viewmodels/montar_equipe_view_model.dart';

// Escolha dos encarregados da equipe do supervisor. Fecha com a equipe salva.
class MontarEquipePage extends StatelessWidget {
  final String supervisorMatricula;
  final List<EncarregadoDaEquipe> equipeAtual;

  const MontarEquipePage({
    super.key,
    required this.supervisorMatricula,
    required this.equipeAtual,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => context
          .read<FabricaDeViewModels>()
          .montarEquipe(supervisorMatricula, equipeAtual)
        ..carregar(),
      child: const MontarEquipeView(),
    );
  }
}

class MontarEquipeView extends StatefulWidget {
  const MontarEquipeView({super.key});

  @override
  State<MontarEquipeView> createState() => _MontarEquipeViewState();
}

class _MontarEquipeViewState extends State<MontarEquipeView> {
  late final _vm = context.read<MontarEquipeViewModel>();

  Future<void> _salvar() async {
    final salvo = await _vm.salvar();
    if (!mounted) return;
    if (salvo.erro != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(salvo.erro!)));
      return;
    }
    Navigator.of(context).pop(salvo.equipe);
  }

  Widget _lista(MontarEquipeViewModel vm) => ListView.builder(
        itemCount: vm.visiveis.length,
        itemBuilder: (_, i) {
          final e = vm.visiveis[i];
          return CheckboxListTile(
            dense: true,
            value: vm.marcado(e),
            title: Text(e.nome, style: const TextStyle(fontSize: 14)),
            subtitle:
                Text(vm.subtituloDe(e), style: const TextStyle(fontSize: 12)),
            onChanged: (sim) => vm.marcar(e, sim == true),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final cores = CoresDaObra.de(context);
    final vm = context.watch<MontarEquipeViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha equipe'),
        actions: [
          // Na cor do cabeçalho: a primária é a mesma do fundo e o Salvar
          // ficava invisível.
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: cores.noCabecalho,
              disabledForegroundColor: cores.noCabecalhoSuave,
            ),
            onPressed: vm.salvando ? null : _salvar,
            child: Text(vm.salvando ? 'Salvando…' : 'Salvar'),
          ),
        ],
      ),
      body: vm.carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    onChanged: vm.definirFiltro,
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(Icons.search),
                      labelText: 'Buscar por nome ou matrícula',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(vm.selecionados,
                        style: Theme.of(context).textTheme.labelMedium),
                  ),
                ),
                Expanded(
                  child: vm.semEncarregados
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'Nenhum encarregado encontrado no apontamento '
                              'dos últimos dias. Verifique a conexão e se o '
                              'apontamento foi importado.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : _lista(vm),
                ),
              ],
            ),
    );
  }
}
