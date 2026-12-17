abstract final class AppConfig {
  static const String supabaseUrl = 'https://lsrjjyybcvszuxksruqm.supabase.co';

  // Chave pública: vai dentro do APK. Quem protege os dados são as regras de RLS.
  static const String supabaseChavePublica =
      'sb_publishable_bW3-cH1lwHiQRl9PNPa-nA_fsiJXuDz';

  static const String bucketFotos = 'fotos';
  static const String bucketDados = 'dados';

  // A API gratuita do Open-Meteo é para uso não comercial. Para uso na
  // empresa, contratar uma chave e trocar por customer-api.open-meteo.com.
  static const String openMeteoUrl = 'https://api.open-meteo.com/v1/forecast';
  static const String fusoDaObra = 'America/Sao_Paulo';

  static const String sateliteUrl =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile';

  static const String pacoteDoApp = 'com.example.namer_app';
  static const String userAgent = 'RDO cbm';

  static const Duration tempoDeConexao = Duration(seconds: 8);
  static const Duration tempoDeResposta = Duration(seconds: 10);
  static const Duration tempoDaPecaDoMapa = Duration(seconds: 8);
  static const Duration tempoSemDadosNoDownload = Duration(seconds: 60);

  // Sem limite, um envio preso no 4G fraco deixava a sincronização
  // "em andamento" até o app fechar.
  static const Duration tempoDaFoto = Duration(seconds: 90);
  static const Duration tempoDaGravacao = Duration(seconds: 30);

  static const int paginaDoSupabase = 1000;
  static const int larguraMaximaDaFoto = 1920;

  // "arquivo" pode ter pastas (010152/20261016-1203/KMxEst.csv): codifica
  // cada parte, sem trocar as barras.
  static String urlPublica(String bucket, String arquivo) =>
      '$supabaseUrl/storage/v1/object/public/$bucket/'
      '${arquivo.split('/').map(Uri.encodeComponent).join('/')}';
}
