import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/core/rede/cliente_http.dart';

class _AdaptadorFalso implements HttpClientAdapter {
  _AdaptadorFalso(this.responder);

  final Future<ResponseBody> Function(RequestOptions pedido) responder;
  final pedidos = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) {
    pedidos.add(options);
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

ClienteHttp _cliente(_AdaptadorFalso adaptador) =>
    ClienteHttp(Dio()..httpClientAdapter = adaptador);

ResponseBody _json(Object corpo, {int status = 200}) => ResponseBody.fromString(
      jsonEncode(corpo),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType]
      },
    );

void main() {
  late Directory pasta;

  setUp(() => pasta = Directory.systemTemp.createTempSync('cliente_http'));
  tearDown(() => pasta.deleteSync(recursive: true));

  test('getJson devolve o corpo e manda os parâmetros', () async {
    final adaptador = _AdaptadorFalso((_) async => _json({'ok': true}));
    final json = await _cliente(adaptador)
        .getJson('https://api.teste/v1', parametros: {'latitude': '-19.9'});
    expect(json, {'ok': true});
    expect(adaptador.pedidos.single.uri.queryParameters['latitude'], '-19.9');
  });

  test('status de erro vira RespostaHttp com o código', () async {
    final adaptador =
        _AdaptadorFalso((_) async => _json({'erro': 'x'}, status: 404));
    await expectLater(
      _cliente(adaptador).getJson('https://api.teste/v1'),
      throwsA(isA<RespostaHttp>()
          .having((f) => f.status, 'status', 404)
          .having((f) => f.naoEncontrado, 'naoEncontrado', isTrue)),
    );
  });

  test('tempo esgotado vira TempoEsgotado', () async {
    final adaptador = _AdaptadorFalso((pedido) async => throw DioException(
        requestOptions: pedido, type: DioExceptionType.receiveTimeout));
    await expectLater(_cliente(adaptador).getBytes('https://api.teste/peca'),
        throwsA(isA<TempoEsgotado>()));
  });

  test('sem rede vira SemConexao', () async {
    final adaptador = _AdaptadorFalso(
        (_) async => throw const SocketException('Failed host lookup'));
    await expectLater(_cliente(adaptador).getBytes('https://api.teste/peca'),
        throwsA(isA<SemConexao>()));
  });

  test('download avisa o progresso e só aparece inteiro no destino', () async {
    final partes = [List.filled(60, 1), List.filled(40, 2)];
    final adaptador = _AdaptadorFalso((_) async => ResponseBody(
          Stream.fromIterable(partes.map(Uint8List.fromList)),
          200,
          headers: {
            Headers.contentLengthHeader: ['100']
          },
        ));
    final destino = File('${pasta.path}/mapa.zip');
    final progresso = <double>[];

    await _cliente(adaptador).baixarArquivo('https://api.teste/mapa.zip', destino,
        aoProgredir: progresso.add);

    expect(destino.lengthSync(), 100);
    expect(File('${destino.path}.tmp').existsSync(), isFalse);
    expect(progresso.last, 1.0);
  });

  test('download que falha não deixa arquivo nem .tmp', () async {
    final adaptador =
        _AdaptadorFalso((_) async => _json({'erro': 'x'}, status: 500));
    final destino = File('${pasta.path}/mapa.zip');

    await expectLater(
        _cliente(adaptador).baixarArquivo('https://api.teste/mapa.zip', destino),
        throwsA(isA<RespostaHttp>()));
    expect(destino.existsSync(), isFalse);
    expect(File('${destino.path}.tmp').existsSync(), isFalse);
  });
}
