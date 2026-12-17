import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../domain/entities/campos_do_registro.dart';
import '../../domain/regras/correcao_de_registro.dart';
import '../viewmodels/editar_registro_view_model.dart';
import '../widgets/campo_pesquisa_unico.dart';

// Correção de um registro já feito. Devolve os campos corrigidos (ou null se a
// pessoa desistir ou nada mudar); quem chama decide onde gravar (no aparelho
// ou no servidor).
class EditarRegistroPage extends StatelessWidget {
  final CamposDoRegistro campos;

  // Contexto mostrado no topo ("Feito em 12/10 às 08:15", "De João").
  final String subtitulo;

  const EditarRegistroPage({
    super.key,
    required this.campos,
    this.subtitulo = '',
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().editarRegistro(campos)
            ..carregar(),
      child: EditarRegistroView(subtitulo: subtitulo),
    );
  }
}

class EditarRegistroView extends StatefulWidget {
  final String subtitulo;

  const EditarRegistroView({super.key, this.subtitulo = ''});

  @override
  State<EditarRegistroView> createState() => _EditarRegistroViewState();
}

class _EditarRegistroViewState extends State<EditarRegistroView> {
  late final _vm = context.read<EditarRegistroViewModel>();
  late final _quantidade = TextEditingController(text: _vm.quantidadeInicial);
  late final _descricao = TextEditingController(text: _vm.descricaoInicial);

  @override
  void dispose() {
    _quantidade.dispose();
    _descricao.dispose();
    super.dispose();
  }

  void _salvar() {
    final resultado = _vm.salvar(
        textoQuantidade: _quantidade.text, descricao: _descricao.text);
    switch (resultado) {
      case CorrecaoInvalida(:final erro):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(erro)));
      case SemMudanca():
        Navigator.of(context).pop();
      case Corrigido(:final campos):
        Navigator.of(context).pop(campos);
    }
  }

  void _semMedicao() {
    _quantidade.clear();
    _vm.escolherUnidade(null);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EditarRegistroViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Corrigir registro')),
      body: vm.carregando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _Explicacao(subtitulo: widget.subtitulo),
                ..._local(vm),
                ..._servico(vm),
                _Medicao(
                  quantidade: _quantidade,
                  unidade: vm.unidade,
                  aoEscolherUnidade: vm.escolherUnidade,
                  aoLimpar: _semMedicao,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _descricao,
                    minLines: 2,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: 'Descrição'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FilledButton.icon(
                    onPressed: _salvar,
                    icon: const Icon(Icons.check),
                    label: const Text('Salvar correção'),
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _local(EditarRegistroViewModel vm) => [
        CampoPesquisaUnico(
          items: vm.trechos,
          textoPesquisa: 'Trecho',
          initialValue: vm.trecho,
          onSelected: vm.escolherTrecho,
        ),
        if (vm.pedeKm)
          CampoPesquisaUnico(
            items: vm.kms,
            textoPesquisa: 'KM',
            initialValue: vm.km,
            enabled: vm.trecho != null,
            onSelected: vm.escolherKm,
          ),
        if (vm.pedeVia)
          _SeletorDeVia(
            vias: vm.vias,
            escolhida: vm.via,
            aoEscolher: vm.escolherVia,
          ),
        if (vm.pedeEstaca) ...[
          CampoPesquisaUnico(
            items: vm.rotulosDasEstacas,
            textoPesquisa: 'Estaca inicial',
            initialValue: vm.rotuloNoCampo(vm.estacaInicial),
            enabled: vm.temEstacas,
            onSelected: vm.escolherEstacaInicial,
          ),
          CampoPesquisaUnico(
            items: vm.rotulosDasEstacas,
            textoPesquisa: 'Estaca final',
            initialValue: vm.rotuloNoCampo(vm.estacaFinal),
            enabled: vm.temEstacas,
            onSelected: vm.escolherEstacaFinal,
          ),
        ],
      ];

  List<Widget> _servico(EditarRegistroViewModel vm) => [
        CampoPesquisaUnico(
          items: vm.atividades,
          textoPesquisa: 'Atividade',
          initialValue: vm.atividade,
          enabled: vm.trecho != null,
          onSelected: vm.escolherAtividade,
        ),
        CampoPesquisaUnico(
          items: vm.servicos,
          textoPesquisa: 'Serviço',
          initialValue: vm.servico,
          enabled: vm.atividade != null,
          onSelected: vm.escolherServico,
        ),
        CampoPesquisaUnico(
          items: vm.passos,
          textoPesquisa: 'Passo do serviço',
          initialValue: vm.passo,
          enabled: vm.passos.isNotEmpty,
          onSelected: vm.escolherPasso,
        ),
      ];
}

class _Explicacao extends StatelessWidget {
  final String subtitulo;

  const _Explicacao({required this.subtitulo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Text(
        [
          if (subtitulo.isNotEmpty) subtitulo,
          'Data, hora, coordenada e minimapa da foto não mudam. '
              'O carimbo das fotos é refeito com os dados corrigidos.',
        ].join('\n'),
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

// Sentido da via em pista dupla (a primeira é a sul, a segunda a norte).
class _SeletorDeVia extends StatelessWidget {
  final List<String> vias;
  final String? escolhida;
  final ValueChanged<String?> aoEscolher;

  const _SeletorDeVia({
    required this.vias,
    required this.escolhida,
    required this.aoEscolher,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SegmentedButton<String>(
        segments: [
          ButtonSegment(
              value: vias[0],
              label: Text(vias[0]),
              icon: const Icon(Icons.south)),
          ButtonSegment(
              value: vias[1],
              label: Text(vias[1]),
              icon: const Icon(Icons.north)),
        ],
        selected: {if (escolhida != null) escolhida!},
        emptySelectionAllowed: true,
        onSelectionChanged: (selecao) =>
            aoEscolher(selecao.isEmpty ? null : selecao.first),
      ),
    );
  }
}

// Quantidade e unidade da medição; o X tira a medição.
class _Medicao extends StatelessWidget {
  final TextEditingController quantidade;
  final String? unidade;
  final ValueChanged<String?> aoEscolherUnidade;
  final VoidCallback aoLimpar;

  const _Medicao({
    required this.quantidade,
    required this.unidade,
    required this.aoEscolherUnidade,
    required this.aoLimpar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: quantidade,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Quantidade'),
            ),
          ),
          const SizedBox(width: 12),
          DropdownButton<String>(
            value: unidade,
            hint: const Text('Unidade'),
            items: [
              for (final u in unidadesDeMedicao)
                DropdownMenuItem(value: u, child: Text(u)),
            ],
            onChanged: aoEscolherUnidade,
          ),
          if (unidade != null)
            IconButton(
              tooltip: 'Sem medição',
              icon: const Icon(Icons.clear),
              onPressed: aoLimpar,
            ),
        ],
      ),
    );
  }
}
