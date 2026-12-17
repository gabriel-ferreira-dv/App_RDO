import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/rotas.dart';
import '../../../../core/obra/obra_atual.dart';
import '../../../mapa/domain/regras/mapas_da_obra.dart';
import '../../../notificacoes/mensagens_service.dart';
import '../../../sincronizacao/atualizacao_dados_service.dart';
import '../../../sincronizacao/presentation/widgets/atualizacao_app_dialogo.dart';
import '../viewmodels/home_view_model.dart';

// Os avisos da abertura do app, cada um quando o dado chega. [context] é o
// da casca, que fica montada enquanto houver sessão.
void acompanharAvisosDaAbertura(
  BuildContext context, {
  required HomeViewModel vm,
  required VoidCallback aoAbrirAtualizacoes,
  required VoidCallback aoSair,
}) {
  vm.dadosVerificados.then((resultado) {
    if (context.mounted) {
      _avisarDadosNovos(context, resultado, aoAbrirAtualizacoes);
    }
  });
  vm.sessaoExpirada.then((expirou) {
    if (expirou && context.mounted) _avisarSessaoExpirada(context, aoSair);
  });
  // O aviso de privacidade da filial pode ter mudado no Supabase: pede ciência do aviso antes de verificar atualização do app.
  vm.obraSincronizada.then((_) async {
    if (!context.mounted) return;
    await _pedirCienciaDoAviso(context, vm);
    if (!context.mounted) return;
    _verificarAtualizacaoDoApp(context, vm);
    _mostrarMensagensDoGestor(context, vm);
  });
}

// Primeira abertura deste usuário, ou versão nova do aviso de privacidade
// da filial no Supabase: mostra o aviso e espera o "Li e entendi" (LGPD,
// art. 9º).
Future<void> _pedirCienciaDoAviso(
    BuildContext context, HomeViewModel vm) async {
  // Sem aviso pendente (já leu, ou sem internet e nunca baixado): segue.
  final aviso = await vm.avisoPendente();
  if (aviso == null) return;
  // No initState o Navigator ainda está montando a casca.
  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted) return;
  await Rotas.avisoDePrivacidade(context,
      email: vm.usuario.email, avisoPendente: aviso);
}

// Versão nova do app no Supabase (ver supabase/versao_app.sql).
Future<void> _verificarAtualizacaoDoApp(
    BuildContext context, HomeViewModel vm) async {
  final atualizacao = await vm.verificarAtualizacaoDoApp();
  if (atualizacao == null || !context.mounted) return;
  await oferecerAtualizacaoDoApp(context, atualizacao, baixar: vm.baixarVersao);
}

Future<void> _mostrarMensagensDoGestor(
    BuildContext context, HomeViewModel vm) async {
  final mensagens = await vm.mensagensNovas();
  for (final mensagem in mensagens) {
    vm.notificarMensagem(mensagem);
    if (!context.mounted) return;
    await _mostrarMensagem(context, mensagem);
  }
}

Future<void> _mostrarMensagem(BuildContext context, MensagemDoGestor mensagem) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.campaign),
      title: Text(mensagem.titulo),
      content: Text(mensagem.corpo),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

void _avisarDadosNovos(BuildContext context, ResultadoVerificacao resultado,
    VoidCallback aoAbrirAtualizacoes) {
  final obra = context.read<ObraAtual>();
  if (resultado.csvsAtualizados.isNotEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        'Dados do projeto atualizados: ${resultado.csvsAtualizados.join(', ')}',
      ),
    ));
  }
  if (resultado.overlaysNovos.isNotEmpty) {
    final mapas =
        resultado.overlaysNovos.map(obra.config.rotuloDoMapa).join(' e ');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      duration: const Duration(seconds: 8),
      // "Para baixar": o primeiro download de cada mapa também vem por aqui.
      content: Text(
        '$mapas para '
        'baixar — abra a tela de Atualizações, de preferência no Wi-Fi',
      ),
      action: SnackBarAction(label: 'Abrir', onPressed: aoAbrirAtualizacoes),
    ));
  }
}

// Barra fixa, e não SnackBar: o problema só passa com novo login.
void _avisarSessaoExpirada(BuildContext context, VoidCallback aoSair) {
  // Depois do primeiro quadro: no initState o Scaffold ainda não existe.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        content: const Text(
          'Sua sessão expirou. Entre novamente para atualizar seu perfil — '
          'sem isso, mudanças feitas pelo administrador não chegam neste '
          'aparelho.',
        ),
        leading: const Icon(Icons.gpp_maybe_outlined),
        actions: [
          TextButton(
            onPressed: () =>
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
            child: const Text('Agora não'),
          ),
          FilledButton(
            // Mesmo caminho do "Sair" do menu (o main cuida do logout).
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              aoSair();
            },
            child: const Text('Entrar de novo'),
          ),
        ],
      ),
    );
  });
}
