import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../app/rotas.dart';
import '../../models/usuario.dart';
import '../viewmodels/login_view_model.dart';
import '../widgets/cabecalho_do_login.dart';

class LoginPage extends StatelessWidget {
  final void Function(Usuario usuario) aoLogar;

  const LoginPage({super.key, required this.aoLogar});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => context.read<FabricaDeViewModels>().login(),
      child: LoginView(aoLogar: aoLogar),
    );
  }
}

class LoginView extends StatefulWidget {
  final void Function(Usuario usuario) aoLogar;

  const LoginView({super.key, required this.aoLogar});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late final _vm = context.read<LoginViewModel>();

  final _nomeController = TextEditingController();
  final _matriculaController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  @override
  void dispose() {
    _nomeController.dispose();
    _matriculaController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final usuario = await _vm.enviar(
      email: _emailController.text,
      senha: _senhaController.text,
      nome: _nomeController.text,
      matricula: _matriculaController.text,
    );
    if (usuario != null && mounted) widget.aoLogar(usuario);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<LoginViewModel>();
    final erro = vm.erro;
    // Ícones claros na barra de status, sobre o cabeçalho grafite.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              CabecalhoDoLogin(
                subtitulo: vm.modoCadastro
                    ? 'Crie sua conta para começar'
                    : 'Entre para continuar',
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    // Sobe sobre o cabeçalho.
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
                                children: [
                                  if (vm.modoCadastro) ...[
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: TextField(
                                        controller: _nomeController,
                                        textInputAction: TextInputAction.next,
                                        decoration: const InputDecoration(
                                          labelText: 'Nome',
                                          prefixIcon:
                                              Icon(Icons.person_outline),
                                        ),
                                      ),
                                    ),
                                    // Matrícula do sistema corporativo: é por ela que o
                                    // relatório encontra a equipe do encarregado no
                                    // apontamento (campo "051395::NOME").
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: TextField(
                                        controller: _matriculaController,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        decoration: const InputDecoration(
                                          labelText: 'Matrícula',
                                          hintText: 'ex.: 051395',
                                          helperText:
                                              'Matrícula CBM, a mesma que está no crachá',
                                          prefixIcon:
                                              Icon(Icons.badge_outlined),
                                        ),
                                      ),
                                    ),
                                  ],
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: TextField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      decoration: const InputDecoration(
                                        labelText: 'E-mail',
                                        prefixIcon: Icon(Icons.mail_outline),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: TextField(
                                      controller: _senhaController,
                                      obscureText: !vm.senhaVisivel,
                                      onSubmitted: (_) => _enviar(),
                                      decoration: InputDecoration(
                                        labelText: 'Senha',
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
                                  // A informação vem antes da coleta (LGPD,
                                  // art. 9º).
                                  if (vm.modoCadastro)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: Text(
                                        'Ao se cadastrar, seus dados são '
                                        'usados como explica o aviso de '
                                        'privacidade (link abaixo).',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: vm.carregando ? null : _enviar,
                                      child: vm.carregando
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(vm.modoCadastro
                                              ? 'Cadastrar'
                                              : 'Entrar'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: vm.carregando ? null : vm.alternarModo,
                            child: Text(
                              vm.modoCadastro
                                  ? 'Já tenho conta — Entrar'
                                  : 'Não tenho conta — Cadastrar',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => Rotas.avisoDePrivacidade(context),
                            icon: const Icon(Icons.privacy_tip_outlined,
                                size: 18),
                            label: const Text('Aviso de privacidade'),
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
