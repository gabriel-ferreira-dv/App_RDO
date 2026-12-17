import 'package:flutter/foundation.dart';

import '../../../../core/estado/descarte_seguro.dart';

// Troca da senha provisória. Quando dá certo, o AuthService avisa o app, que
// troca a tela pela Home.
class TrocaDeSenhaViewModel extends ChangeNotifier with DescarteSeguro {
  TrocaDeSenhaViewModel({
    required Future<String?> Function(String novaSenha) trocarSenha,
  }) : _trocarSenha = trocarSenha;

  final Future<String?> Function(String novaSenha) _trocarSenha;

  String _nova = '';
  String _confirmacao = '';
  bool _carregando = false;
  bool _senhaVisivel = false;
  String? _erro;

  bool get carregando => _carregando;
  bool get senhaVisivel => _senhaVisivel;
  String? get erro => _erro;

  // As mesmas regras da troca de senha do painel.
  bool get temTamanho => _nova.length >= 8;
  bool get temLetra => RegExp(r'\p{L}', unicode: true).hasMatch(_nova);
  bool get temNumero => RegExp(r'\d').hasMatch(_nova);
  bool get confere => _nova.isNotEmpty && _nova == _confirmacao;
  bool get valida => temTamanho && temLetra && temNumero && confere;

  void mudarNova(String senha) => mudar(() => _nova = senha);

  void mudarConfirmacao(String senha) => mudar(() => _confirmacao = senha);

  void alternarSenhaVisivel() => mudar(() => _senhaVisivel = !_senhaVisivel);

  Future<void> salvar() async {
    if (!valida) {
      mudar(() => _erro = 'A nova senha ainda não atende às regras abaixo');
      return;
    }
    mudar(() {
      _carregando = true;
      _erro = null;
    });
    final erro = await _trocarSenha(_nova);
    mudar(() {
      _carregando = false;
      _erro = erro;
    });
  }
}
