import 'dart:io';

import 'package:dio/dio.dart';

sealed class FalhaDeRede implements Exception {
  const FalhaDeRede();

  String get mensagem;

  factory FalhaDeRede.de(DioException e) => switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          const TempoEsgotado(),
        DioExceptionType.badResponse =>
          RespostaHttp(e.response?.statusCode ?? 0),
        DioExceptionType.cancel => const Cancelada(),
        DioExceptionType.connectionError => const SemConexao(),
        _ when e.error is SocketException => const SemConexao(),
        _ => Desconhecida('${e.error ?? e.message}'),
      };

  @override
  String toString() => mensagem;
}

final class SemConexao extends FalhaDeRede {
  const SemConexao();

  @override
  String get mensagem => 'Sem conexão com a internet';
}

final class TempoEsgotado extends FalhaDeRede {
  const TempoEsgotado();

  @override
  String get mensagem => 'O servidor demorou demais para responder';
}

final class RespostaHttp extends FalhaDeRede {
  const RespostaHttp(this.status);

  final int status;

  bool get naoEncontrado => status == 404;

  @override
  String get mensagem => 'O servidor respondeu com erro $status';
}

final class Cancelada extends FalhaDeRede {
  const Cancelada();

  @override
  String get mensagem => 'Operação cancelada';
}

final class Desconhecida extends FalhaDeRede {
  const Desconhecida(this.detalhe);

  final String detalhe;

  @override
  String get mensagem => 'Falha de rede: $detalhe';
}
