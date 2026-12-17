import 'package:flutter/foundation.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../models/usuario.dart';

typedef Entrar = Future<String?> Function(String email, String senha);

typedef Cadastrar = Future<String?> Function(
    String nome, String email, String senha, String matricula);

// Entrar ou criar a conta. As ações devolvem o erro (null = deu certo).
class LoginViewModel extends ChangeNotifier with DescarteSeguro {
  LoginViewModel({
    required Entrar entrar,
    required Cadastrar cadastrar,
    required Usuario? Function() usuarioLogado,
  })  : _entrar = entrar,
        _cadastrar = cadastrar,
        _usuarioLogado = usuarioLogado;

  final Entrar _entrar;
  final Cadastrar _cadastrar;
  final Usuario? Function() _usuarioLogado;

  bool _modoCadastro = false;
  bool _carregando = false;
  bool _senhaVisivel = false;
  String? _erro;

  bool get modoCadastro => _modoCadastro;
  bool get carregando => _carregando;
  bool get senhaVisivel => _senhaVisivel;
  String? get erro => _erro;

  void alternarModo() => mudar(() {
        _modoCadastro = !_modoCadastro;
        _erro = null;
      });

  void alternarSenhaVisivel() => mudar(() => _senhaVisivel = !_senhaVisivel);

  // O usuário que entrou; null com o motivo em [erro].
  Future<Usuario?> enviar({
    required String email,
    required String senha,
    String nome = '',
    String matricula = '',
  }) async {
    email = email.trim();
    nome = nome.trim();
    matricula = matricula.trim();
    final invalido = _validar(email, senha, nome, matricula);
    if (invalido != null) {
      mudar(() => _erro = invalido);
      return null;
    }

    mudar(() {
      _carregando = true;
      _erro = null;
    });
    final erro = _modoCadastro
        ? await _cadastrar(nome, email, senha, matricula)
        : await _entrar(email, senha);
    mudar(() {
      _carregando = false;
      _erro = erro;
    });
    return erro == null ? _usuarioLogado() : null;
  }

  String? _validar(String email, String senha, String nome, String matricula) {
    if (email.isEmpty || senha.isEmpty) return 'Preencha e-mail e senha';
    if (_modoCadastro && nome.isEmpty) return 'Preencha o nome';
    if (_modoCadastro && matricula.isEmpty) return 'Preencha a matrícula';
    return null;
  }
}
