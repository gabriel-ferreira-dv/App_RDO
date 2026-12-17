import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../features/auth/models/usuario.dart';
import 'composicao/servicos.dart';

// Camera
typedef InicioDoApp = ({List<CameraDescription> cameras, Usuario? usuario});

Future<InicioDoApp> inicializarApp(Servicos s) async {
  // A Roboto do carimbo vai dentro do APK: a licença dela entra na lista.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Roboto'],
        await rootBundle.loadString('assets/fonts/roboto_license.txt'));
  });

  // Sem Supabase o app segue offline só a sincronização para.
  try {
    await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseChavePublica);
  } catch (e) {
    debugPrint('Supabase indisponível: $e');
  }

  // Pasta dos dados baixados; se falhar, vale o que vem no APK.
  try {
    await s.dadosRemotos.preparar();
  } catch (e) {
    debugPrint('Dados remotos indisponíveis: $e');
  }

  // Config da obra e grupos de mapa guardados no aparelho, o servidor é lido depois.
  await s.configDaObra.carregarDoAparelho();
  await s.permissaoMapas.carregarDoAparelho();
  await s.turnoNoturno.carregarDoAparelho();
  // Claro ou escuro, se o usuário já escolheu.
  await s.modoDoTema.carregar();

  List<CameraDescription> cameras = [];
  try {
    cameras = await availableCameras();
  } catch (e) {
    debugPrint('Erro ao obter câmeras: $e');
  }

  // Sessão salva abre direto na Home.
  Usuario? usuario;
  try {
    usuario = await s.auth.restaurarSessao();
  } catch (e) {
    debugPrint('Erro ao restaurar sessão: $e');
  }
  // Cópias antigas da senha (sem sal) viram o formato novo, sem atrasar a abertura.
  unawaited(s.auth.protegerCopiasAntigas());

  // Envio quando a rede voltar, mesmo com o app fechado.
  await s.envio.iniciarNoApp();

  return (cameras: cameras, usuario: usuario);
}
