import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/features/auth/models/usuario.dart';
import 'package:namer_app/features/auth/presentation/viewmodels/login_view_model.dart';
import 'package:namer_app/features/auth/presentation/viewmodels/troca_de_senha_view_model.dart';

final _usuario = Usuario(
    id: 1, nome: 'Ana', email: 'ana@obra.com', senhaHash: '', criadoEm: '');

void main() {
  group('Login', () {
    late List<List<String>> chamadas;
    String? recusa;

    LoginViewModel novo() => LoginViewModel(
          entrar: (email, senha) async {
            chamadas.add(['entrar', email, senha]);
            return recusa;
          },
          cadastrar: (nome, email, senha, matricula) async {
            chamadas.add(['cadastrar', nome, email, senha, matricula]);
            return recusa;
          },
          usuarioLogado: () => _usuario,
        );

    setUp(() {
      chamadas = [];
      recusa = null;
    });

    test('sem e-mail ou senha não chama o servidor', () async {
      final vm = novo();
      expect(await vm.enviar(email: '  ', senha: 'x'), isNull);
      expect(vm.erro, 'Preencha e-mail e senha');
      expect(chamadas, isEmpty);
    });

    test('entrou: devolve o usuário logado, e-mail sem espaços', () async {
      final vm = novo();
      expect(await vm.enviar(email: ' ana@obra.com ', senha: 'abc1'),
          same(_usuario));
      expect(chamadas, [
        ['entrar', 'ana@obra.com', 'abc1']
      ]);
      expect(vm.erro, isNull);
      expect(vm.carregando, isFalse);
    });

    test('recusado: o motivo fica em erro', () async {
      recusa = 'E-mail ou senha incorretos';
      final vm = novo();
      expect(await vm.enviar(email: 'ana@obra.com', senha: 'x'), isNull);
      expect(vm.erro, 'E-mail ou senha incorretos');
      expect(vm.carregando, isFalse);
    });

    test('cadastro pede nome e matrícula antes do servidor', () async {
      final vm = novo()..alternarModo();
      await vm.enviar(email: 'ana@obra.com', senha: 'x');
      expect(vm.erro, 'Preencha o nome');
      await vm.enviar(email: 'ana@obra.com', senha: 'x', nome: 'Ana');
      expect(vm.erro, 'Preencha a matrícula');
      expect(chamadas, isEmpty);

      await vm.enviar(
          email: 'ana@obra.com', senha: 'x', nome: ' Ana ', matricula: ' 051 ');
      expect(chamadas, [
        ['cadastrar', 'Ana', 'ana@obra.com', 'x', '051']
      ]);
    });

    test('trocar entre entrar e cadastrar limpa o erro', () async {
      final vm = novo();
      await vm.enviar(email: '', senha: '');
      vm.alternarModo();
      expect(vm.modoCadastro, isTrue);
      expect(vm.erro, isNull);
    });
  });

  group('Troca de senha', () {
    late List<String> enviadas;
    String? recusa;

    TrocaDeSenhaViewModel novo() =>
        TrocaDeSenhaViewModel(trocarSenha: (s) async {
          enviadas.add(s);
          return recusa;
        });

    setUp(() {
      enviadas = [];
      recusa = null;
    });

    test('regras conferidas a cada letra', () {
      final vm = novo()..mudarNova('12345678');
      expect([vm.temTamanho, vm.temLetra, vm.temNumero], [true, false, true]);
      vm.mudarNova('ção1');
      expect([vm.temTamanho, vm.temLetra, vm.temNumero], [false, true, true]);
      vm.mudarNova('concreto1');
      expect(vm.confere, isFalse);
      vm.mudarConfirmacao('concreto1');
      expect(vm.valida, isTrue);
    });

    test('fora das regras não vai para o servidor', () async {
      final vm = novo()
        ..mudarNova('curta1')
        ..mudarConfirmacao('curta1');
      await vm.salvar();
      expect(vm.erro, 'A nova senha ainda não atende às regras abaixo');
      expect(enviadas, isEmpty);
    });

    test('válida vai para o servidor; a recusa aparece', () async {
      recusa = 'Sem internet';
      final vm = novo()
        ..mudarNova('concreto1')
        ..mudarConfirmacao('concreto1');
      await vm.salvar();
      expect(enviadas, ['concreto1']);
      expect(vm.erro, 'Sem internet');
      expect(vm.carregando, isFalse);
    });
  });
}
