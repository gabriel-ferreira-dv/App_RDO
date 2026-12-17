import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/botao_do_tema.dart';
import '../../../auth/models/usuario.dart';
import '../../../registro/presentation/viewmodels/formulario_de_registro.dart';
import '../../../registro/presentation/widgets/progresso_das_etapas.dart';
import '../../inicio_service.dart';
import '../viewmodels/home_view_model.dart';
import 'menu_da_conta.dart';
import 'saudacao_do_inicio.dart';

PreferredSizeWidget barraDoTopoDaHome({
  required AbaDaHome aba,
  required String titulo,
  required String filial,
  required Usuario usuario,
  required VoidCallback aoSair,
}) {
  // Ao lado das iniciais do usuário, o botão de claro/escuro.
  final acoes = [
    const BotaoDoTema(),
    MenuDaConta(usuario: usuario, aoSair: aoSair),
  ];

  if (aba == AbaDaHome.inicio) {
    final nome = usuario.nome.trim();
    return AppBar(
      toolbarHeight: 68,
      title: SaudacaoDoInicio(
        filial: filial,
        saudacao: saudacao(DateTime.now()),
        primeiroNome: nome.isEmpty ? '' : nome.split(' ').first,
      ),
      actions: acoes,
    );
  }

  // No registro, a barra mostra a etapa e a seta volta do Serviço ao Local.
  if (aba == AbaDaHome.registro) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight + 34),
      child: Selector<FormularioDeRegistro, EtapaDoRegistro>(
        selector: (_, f) => f.etapa,
        builder: (context, etapa, _) => AppBar(
          leading: etapa == EtapaDoRegistro.servico
              ? BackButton(
                  onPressed: context.read<FormularioDeRegistro>().voltar)
              : null,
          title: Text(titulo),
          actions: acoes,
          bottom: ProgressoDasEtapas(etapa: etapa),
        ),
      ),
    );
  }

  return AppBar(title: Text(titulo), actions: acoes);
}
