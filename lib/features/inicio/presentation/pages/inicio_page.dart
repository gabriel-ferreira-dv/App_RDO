import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../auth/models/usuario.dart';
import '../viewmodels/inicio_view_model.dart';
import '../widgets/painel_do_inicio.dart';

// Aba Início: busca o resumo do dia e acompanha o envio; o conteúdo é o
// PainelDoInicio. A navegação é da casca (HomePage), que passa os atalhos.
class InicioPage extends StatelessWidget {
  final Usuario usuario;
  final bool ehSupervisor;
  final bool ehAdmin;
  final VoidCallback aoNovoRegistro;
  final VoidCallback aoVerHistorico;
  final VoidCallback aoVerParadas;
  final VoidCallback aoVerRelatorio;
  final VoidCallback aoVerEquipe;
  final VoidCallback aoVerRegistrosDosUsuarios;
  final VoidCallback aoVerAtualizacoes;
  final VoidCallback aoVerComoUsar;

  const InicioPage({
    super.key,
    required this.usuario,
    required this.ehSupervisor,
    this.ehAdmin = false,
    required this.aoNovoRegistro,
    required this.aoVerHistorico,
    required this.aoVerParadas,
    required this.aoVerRelatorio,
    required this.aoVerEquipe,
    required this.aoVerRegistrosDosUsuarios,
    required this.aoVerAtualizacoes,
    required this.aoVerComoUsar,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().inicio(usuario)..carregar(),
      child: InicioView(
        ehSupervisor: ehSupervisor,
        ehAdmin: ehAdmin,
        aoNovoRegistro: aoNovoRegistro,
        aoVerHistorico: aoVerHistorico,
        aoVerParadas: aoVerParadas,
        aoVerRelatorio: aoVerRelatorio,
        aoVerEquipe: aoVerEquipe,
        aoVerRegistrosDosUsuarios: aoVerRegistrosDosUsuarios,
        aoVerAtualizacoes: aoVerAtualizacoes,
        aoVerComoUsar: aoVerComoUsar,
      ),
    );
  }
}

class InicioView extends StatelessWidget {
  final bool ehSupervisor;
  final bool ehAdmin;
  final VoidCallback aoNovoRegistro;
  final VoidCallback aoVerHistorico;
  final VoidCallback aoVerParadas;
  final VoidCallback aoVerRelatorio;
  final VoidCallback aoVerEquipe;
  final VoidCallback aoVerRegistrosDosUsuarios;
  final VoidCallback aoVerAtualizacoes;
  final VoidCallback aoVerComoUsar;

  const InicioView({
    super.key,
    required this.ehSupervisor,
    this.ehAdmin = false,
    required this.aoNovoRegistro,
    required this.aoVerHistorico,
    required this.aoVerParadas,
    required this.aoVerRelatorio,
    required this.aoVerEquipe,
    required this.aoVerRegistrosDosUsuarios,
    required this.aoVerAtualizacoes,
    required this.aoVerComoUsar,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InicioViewModel>();
    return RefreshIndicator(
      onRefresh: vm.atualizar,
      child: PainelDoInicio(
        envio: vm.envio,
        resumo: vm.resumo,
        ehSupervisor: ehSupervisor,
        ehAdmin: ehAdmin,
        aoNovoRegistro: aoNovoRegistro,
        aoVerHistorico: aoVerHistorico,
        aoVerParadas: aoVerParadas,
        aoVerRelatorio: aoVerRelatorio,
        aoVerEquipe: aoVerEquipe,
        aoVerRegistrosDosUsuarios: aoVerRegistrosDosUsuarios,
        aoVerAtualizacoes: aoVerAtualizacoes,
        aoVerComoUsar: aoVerComoUsar,
      ),
    );
  }
}
