import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../core/widgets/seletor_de_dia.dart';
import '../../../auth/models/usuario.dart';
import '../viewmodels/paralisacoes_view_model.dart';
import '../widgets/paralisacoes_do_dia.dart';

// Aba "Paradas": as paralisações de um dia, com registrar e retomar.
class ParalisacoesPage extends StatelessWidget {
  final Usuario usuario;

  // Avisa a Home quando algo muda (o ponto vermelho da aba).
  final VoidCallback? aoMudar;

  const ParalisacoesPage({super.key, required this.usuario, this.aoMudar});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          context.read<FabricaDeViewModels>().abaDeParalisacoes(usuario),
      child: ParalisacoesView(usuario: usuario, aoMudar: aoMudar),
    );
  }
}

class ParalisacoesView extends StatelessWidget {
  final Usuario usuario;
  final VoidCallback? aoMudar;

  const ParalisacoesView({super.key, required this.usuario, this.aoMudar});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<ParalisacoesViewModel>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SeletorDeDia(dia: vm.dia, hoje: vm.hoje, aoMudar: vm.mudarDia),
        const SizedBox(height: 8),
        // A chave recria o cartão (e o ViewModel dele) ao trocar de dia.
        ParalisacoesDoDia(
          key: ValueKey(vm.dia),
          usuario: usuario,
          dia: vm.dia,
          aoMudar: aoMudar,
        ),
        const SizedBox(height: 16),
        Text(
          'Registre toda vez que o serviço parar: chuva, falta de material, '
          'máquina quebrada, interferência. O horário, o motivo e as fotos '
          'vão para o RDO e para o relatório do supervisor, e provam que a '
          'parada não foi culpa da obra.',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
