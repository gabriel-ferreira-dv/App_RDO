import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../core/theme/cores_app.dart';
import '../viewmodels/troca_de_senha_view_model.dart';
import '../widgets/cabecalho_do_login.dart';

// Aberta no lugar da Home quando a conta entrou com uma senha provisória
// (perfis_app.trocar_senha). Some sozinha quando a troca é concluída.
class TrocaDeSenhaPage extends StatelessWidget {
  final String nome;
  final VoidCallback aoSair;

  const TrocaDeSenhaPage({super.key, required this.nome, required this.aoSair});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => context.read<FabricaDeViewModels>().trocaDeSenha(),
      child: TrocaDeSenhaView(nome: nome, aoSair: aoSair),
    );
  }
}

class TrocaDeSenhaView extends StatelessWidget {
  final String nome;
  final VoidCallback aoSair;

  const TrocaDeSenhaView({super.key, required this.nome, required this.aoSair});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<TrocaDeSenhaViewModel>();
    final erro = vm.erro;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              const CabecalhoDoLogin(subtitulo: 'Defina sua nova senha'),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Transform.translate(
                      offset: const Offset(0, -36),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(
                                      'Olá, $nome. Por segurança, troque '
                                      'a senha provisória que você recebeu.',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: TextField(
                                      obscureText: !vm.senhaVisivel,
                                      textInputAction: TextInputAction.next,
                                      onChanged: vm.mudarNova,
                                      decoration: InputDecoration(
                                        labelText: 'Nova senha',
                                        prefixIcon:
                                            const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          tooltip: vm.senhaVisivel
                                              ? 'Ocultar senha'
                                              : 'Mostrar senha',
                                          icon: Icon(
                                            vm.senhaVisivel
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                          ),
                                          onPressed: vm.alternarSenhaVisivel,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: TextField(
                                      obscureText: !vm.senhaVisivel,
                                      onChanged: vm.mudarConfirmacao,
                                      onSubmitted: (_) => vm.salvar(),
                                      decoration: const InputDecoration(
                                        labelText: 'Confirme a nova senha',
                                        prefixIcon: Icon(Icons.lock_outline),
                                      ),
                                    ),
                                  ),
                                  _Regra(
                                      texto: 'Pelo menos 8 caracteres',
                                      ok: vm.temTamanho),
                                  _Regra(
                                      texto: 'Pelo menos uma letra',
                                      ok: vm.temLetra),
                                  _Regra(
                                      texto: 'Pelo menos um número',
                                      ok: vm.temNumero),
                                  _Regra(
                                      texto: 'As duas senhas iguais',
                                      ok: vm.confere),
                                  const SizedBox(height: 12),
                                  if (erro != null)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            size: 18,
                                            color: theme.colorScheme.error,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              erro,
                                              style: TextStyle(
                                                color: theme.colorScheme.error,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed:
                                          vm.carregando ? null : vm.salvar,
                                      child: vm.carregando
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Salvar e entrar'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: vm.carregando ? null : aoSair,
                            child: const Text('Sair'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Regra extends StatelessWidget {
  final String texto;
  final bool ok;

  const _Regra({required this.texto, required this.ok});

  @override
  Widget build(BuildContext context) {
    final cores = CoresDaObra.de(context);
    final cor = ok ? cores.enviado : cores.neutro;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: cor,
          ),
          const SizedBox(width: 8),
          Text(texto, style: TextStyle(color: cor)),
        ],
      ),
    );
  }
}
