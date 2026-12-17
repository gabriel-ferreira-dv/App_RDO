import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../auth/models/usuario.dart';
import '../../domain/entities/registro_da_equipe.dart';
import '../viewmodels/mapa_avanco_view_model.dart';
import '../widgets/filtros_do_mapa.dart';
import '../widgets/mapa_do_avanco.dart';
import '../widgets/resumo_do_avanco.dart';

// Onde cada serviço foi executado, pintado sobre as estacas do projeto, com
// o acumulado por serviço e KM. Duas versões: a da equipe (supervisor, do
// servidor, por período) e a do encarregado (só o dele, dia a dia).
class MapaAvancoPage extends StatelessWidget {
  // Matrículas da equipe (e a do próprio supervisor).
  final List<String> matriculas;

  // Encarregado vendo o próprio dia; null no mapa da equipe.
  final Usuario? usuario;

  // Dia em que o mapa do encarregado abre.
  final DateTime? dia;

  const MapaAvancoPage.daEquipe({super.key, required this.matriculas})
      : usuario = null,
        dia = null;

  const MapaAvancoPage.doEncarregado(
      {super.key, required Usuario this.usuario, this.dia})
      : matriculas = const [];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final fabrica = context.read<FabricaDeViewModels>();
        final encarregado = usuario;
        final vm = encarregado != null
            ? fabrica.mapaDoEncarregado(encarregado, dia: dia)
            : fabrica.mapaDaEquipe(matriculas);
        return vm..carregar();
      },
      child: const MapaAvancoView(),
    );
  }
}

class MapaAvancoView extends StatefulWidget {
  const MapaAvancoView({super.key});

  @override
  State<MapaAvancoView> createState() => _MapaAvancoViewState();
}

class _MapaAvancoViewState extends State<MapaAvancoView> {
  late final _vm = context.read<MapaAvancoViewModel>();
  final _mapa = MapController();
  final LayerHitNotifier<RegistroDaEquipe> _toque = ValueNotifier(null);
  bool _mapaPronto = false;

  @override
  void dispose() {
    _mapa.dispose();
    _toque.dispose();
    super.dispose();
  }

  // Enquadra os pontos (ou tudo o que está filtrado).
  void _enquadrar([List<LatLng>? pontos]) {
    if (!_mapaPronto || !mounted) return;
    enquadrarNoMapa(_mapa, pontos ?? _vm.pontosFiltrados);
  }

  void _mostrarDetalhes(List<RegistroDaEquipe> registros) {
    if (registros.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final r in registros.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_vm.tituloDoDetalhe(r),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(_vm.subtituloDoDetalhe(r)),
            ),
        ],
      ),
    );
  }

  Widget _mensagem(String texto) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off,
                  size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              Text(texto, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _vm.carregar().then((_) => _enquadrar()),
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapaAvancoViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(vm.titulo)),
      body: Column(
        children: [
          FiltrosDoMapa(
            doEncarregado: vm.doEncarregado,
            carregando: vm.carregando,
            dia: vm.dia,
            hoje: vm.hoje,
            aoMudarDia: (d) => vm.mudarDia(d).then((_) => _enquadrar()),
            periodo: vm.periodo,
            aoEscolherPeriodo: (p) =>
                vm.escolherPeriodo(p).then((_) => _enquadrar()),
            servicos: vm.servicos,
            servico: vm.servico,
            aoEscolherServico: (s) {
              vm.escolherServico(s);
              _enquadrar();
            },
            encarregados: vm.encarregados,
            encarregado: vm.encarregado,
            aoEscolherEncarregado: (m) {
              vm.escolherEncarregado(m);
              _enquadrar();
            },
          ),
          Expanded(
            child: vm.semNadaAinda
                ? const Center(child: CircularProgressIndicator())
                : vm.erro != null
                    ? _mensagem(vm.erro!)
                    : Stack(
                        children: [
                          MapaDoAvanco(
                            controlador: _mapa,
                            toque: _toque,
                            tracos: vm.tracos,
                            eixos: vm.eixos,
                            aoTocar: _mostrarDetalhes,
                            aoFicarPronto: () => _mapaPronto = true,
                          ),
                          if (vm.carregando)
                            const LinearProgressIndicator(minHeight: 3),
                          ResumoDoAvanco(
                            titulo: vm.tituloDoResumo,
                            dica: vm.dicaDoResumo,
                            servicos: vm.resumo,
                            corDe: vm.corDe,
                            numeros: vm.numeros,
                            tituloDoKm: vm.tituloDoKm,
                            aoEnquadrar: _enquadrar,
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
