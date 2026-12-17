import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../domain/entities/aviso_de_privacidade.dart';
import '../viewmodels/privacidade_view_model.dart';
import '../widgets/aviso_indisponivel.dart';
import '../widgets/barra_de_ciencia.dart';
import '../widgets/texto_do_aviso.dart';

// Tela do aviso de privacidade; abra pela rota em app/rotas.dart. A página
// cria o ViewModel uma vez só, no ChangeNotifierProvider (o builder da rota
// pode rodar de novo), e o Provider o descarta ao fechar.
class PrivacidadePage extends StatelessWidget {
  // Quem lê; vazio antes do login.
  final String email;

  // Aviso novo que pede "Li e entendi"; null = só consulta.
  final AvisoDePrivacidade? avisoPendente;

  const PrivacidadePage({super.key, this.email = '', this.avisoPendente});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => context
          .read<FabricaDeViewModels>()
          .privacidade(email: email, avisoPendente: avisoPendente)
        ..carregar(),
      child: const PrivacidadeView(),
    );
  }
}

// Só desenha o estado do ViewModel e repassa os toques.
class PrivacidadeView extends StatefulWidget {
  const PrivacidadeView({super.key});

  @override
  State<PrivacidadeView> createState() => _PrivacidadeViewState();
}

class _PrivacidadeViewState extends State<PrivacidadeView> {
  late final _vm = context.read<PrivacidadeViewModel>();

  Future<void> _confirmar() async {
    if (await _vm.confirmar() && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PrivacidadeViewModel>();
    return PopScope(
      canPop: !vm.pedirCiencia,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Aviso de privacidade'),
          automaticallyImplyLeading: !vm.pedirCiencia,
        ),
        bottomNavigationBar: vm.pedirCiencia
            ? BarraDeCiencia(aoConfirmar: vm.confirmando ? null : _confirmar)
            : null,
        body: switch (vm.situacao) {
          SituacaoDoAviso.carregando =>
            const Center(child: CircularProgressIndicator()),
          SituacaoDoAviso.indisponivel =>
            AvisoIndisponivel(aoTentarDeNovo: vm.carregar),
          SituacaoDoAviso.pronto =>
            TextoDoAviso(versaoEData: vm.versaoEData, linhas: vm.linhas),
        },
      ),
    );
  }
}
