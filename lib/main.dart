import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/composicao/provedores.dart';
import 'app/composicao/servicos.dart';
import 'app/inicializacao.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final servicos = Servicos();
  final inicio = await inicializarApp(servicos);
  runApp(MultiProvider(
    providers: provedoresDoApp(servicos),
    child: MyApp(cameras: inicio.cameras, usuarioInicial: inicio.usuario),
  ));
}
