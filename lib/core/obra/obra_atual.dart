import 'package:flutter/foundation.dart';

import 'config_da_obra.dart';

// Obra em uso. Quem depende dela (mapa, vias, fuso das coordenadas) escuta
// este objeto.
class ObraAtual extends ChangeNotifier {
  ObraAtual([this._config = configPadrao]);

  ConfigDaObra _config;

  ConfigDaObra get config => _config;

  void definir(ConfigDaObra config) {
    if (identical(config, _config)) return;
    _config = config;
    notifyListeners();
  }
}
