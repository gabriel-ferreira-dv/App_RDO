import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../config/app_config.dart';
import 'falha_de_rede.dart';

export 'falha_de_rede.dart';

class ClienteHttp {
  ClienteHttp([Dio? dio])
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: AppConfig.tempoDeConexao,
              receiveTimeout: AppConfig.tempoDeResposta,
              headers: {HttpHeaders.userAgentHeader: AppConfig.userAgent},
            ));

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(String url,
      {Map<String, Object?>? parametros}) async {
    final resposta = await _executar(() => _dio.get<Map<String, dynamic>>(
          url,
          queryParameters: parametros,
          options: Options(responseType: ResponseType.json),
        ));
    return resposta.data ?? const {};
  }

  Future<Uint8List> getBytes(String url, {Duration? limite}) async {
    final resposta = await _executar(() => _dio.get<List<int>>(
          url,
          options:
              Options(responseType: ResponseType.bytes, receiveTimeout: limite),
        ));
    return Uint8List.fromList(resposta.data ?? const []);
  }

  // Grava num .tmp e só renomeia no fim: queda de rede não deixa arquivo
  // pela metade.
  Future<void> baixarArquivo(String url, File destino,
      {void Function(double progresso)? aoProgredir}) async {
    final temporario = File('${destino.path}.tmp');
    try {
      await _executar(() => _dio.download(
            url,
            temporario.path,
            options: Options(receiveTimeout: AppConfig.tempoSemDadosNoDownload),
            onReceiveProgress: aoProgredir == null
                ? null
                : (recebido, total) {
                    if (total > 0) aoProgredir(recebido / total);
                  },
          ));
    } catch (_) {
      if (temporario.existsSync()) temporario.deleteSync();
      rethrow;
    }
    if (destino.existsSync()) destino.deleteSync();
    temporario.renameSync(destino.path);
  }

  void fechar() => _dio.close(force: true);

  Future<Response<T>> _executar<T>(Future<Response<T>> Function() pedido) async {
    try {
      return await pedido();
    } on DioException catch (e) {
      throw FalhaDeRede.de(e);
    }
  }
}
