import 'package:flutter/widgets.dart';
import 'package:namer_app/app/composicao/fabrica_de_view_models.dart';
import 'package:namer_app/features/mapa/domain/entities/estaca_navegavel.dart';
import 'package:namer_app/features/mapa/presentation/viewmodels/escolha_de_estaca_view_model.dart';
import 'package:namer_app/features/paralisacao/domain/entities/paralisacao.dart';
import 'package:namer_app/features/paralisacao/presentation/viewmodels/paralisacao_form_view_model.dart';
import 'package:namer_app/features/privacidade/domain/entities/aviso_de_privacidade.dart';
import 'package:namer_app/features/privacidade/presentation/viewmodels/privacidade_view_model.dart';
import 'package:provider/provider.dart';

// A View com o ViewModel do teste, no lugar do que a página criaria.
Widget comViewModel<T extends ChangeNotifier>(T viewModel, Widget view) =>
    ChangeNotifierProvider<T>.value(value: viewModel, child: view);

// O app com a fábrica do teste, para testar a página inteira.
Widget comFabrica(FabricaDeViewModels fabrica, Widget app) =>
    Provider<FabricaDeViewModels>.value(value: fabrica, child: app);

// Entrega os ViewModels do teste e conta quantos criou. O que o teste não
// passou falha se a página pedir.
class FabricaDeTeste implements FabricaDeViewModels {
  FabricaDeTeste({
    PrivacidadeViewModel Function()? privacidade,
    ParalisacaoFormViewModel Function()? formularioDeParalisacao,
    EscolhaDeEstacaViewModel Function()? escolhaDeEstaca,
  })  : _privacidade = privacidade,
        _formularioDeParalisacao = formularioDeParalisacao,
        _escolhaDeEstaca = escolhaDeEstaca;

  final PrivacidadeViewModel Function()? _privacidade;
  final ParalisacaoFormViewModel Function()? _formularioDeParalisacao;
  final EscolhaDeEstacaViewModel Function()? _escolhaDeEstaca;

  var criados = 0;

  T _criar<T>(T Function()? criar) {
    criados++;
    return criar!();
  }

  @override
  PrivacidadeViewModel privacidade({
    String email = '',
    AvisoDePrivacidade? avisoPendente,
  }) =>
      _criar(_privacidade);

  @override
  ParalisacaoFormViewModel formularioDeParalisacao({
    required int usuarioId,
    required DateTime dia,
    required bool noturno,
    Paralisacao? paralisacao,
  }) =>
      _criar(_formularioDeParalisacao);

  @override
  EscolhaDeEstacaViewModel escolhaDeEstaca(EstacaNavegavel? destinoAtual) =>
      _criar(_escolhaDeEstaca);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
