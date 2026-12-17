import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../features/admin/domain/usecases/carregar_registros_dos_usuarios.dart';
import '../../features/admin/presentation/viewmodels/registros_dos_usuarios_view_model.dart';
import '../../features/auth/models/usuario.dart';
import '../../features/auth/presentation/viewmodels/login_view_model.dart';
import '../../features/auth/presentation/viewmodels/troca_de_senha_view_model.dart';
import '../../features/camera/data/datasources/carimbo_service.dart';
import '../../features/camera/data/datasources/gravacao_da_foto.dart';
import '../../features/camera/presentation/viewmodels/camera_view_model.dart';
import '../../features/historico/presentation/viewmodels/historico_view_model.dart';
import '../../features/inicio/presentation/viewmodels/home_view_model.dart';
import '../../features/inicio/presentation/viewmodels/inicio_view_model.dart';
import '../../features/mapa/domain/entities/estaca_navegavel.dart';
import '../../features/mapa/presentation/viewmodels/escolha_de_estaca_view_model.dart';
import '../../features/mapa/presentation/viewmodels/mapa_view_model.dart';
import '../../features/notificacoes/presentation/viewmodels/atualizacoes_view_model.dart';
import '../../features/paralisacao/domain/entities/paralisacao.dart';
import '../../features/paralisacao/domain/usecases/carregar_paralisacoes_do_dia.dart';
import '../../features/paralisacao/domain/usecases/esta_parado_agora.dart';
import '../../features/paralisacao/domain/usecases/retomar_servico.dart';
import '../../features/paralisacao/domain/usecases/salvar_paralisacao.dart';
import '../../features/paralisacao/presentation/viewmodels/paralisacao_form_view_model.dart';
import '../../features/paralisacao/presentation/viewmodels/paralisacoes_do_dia_view_model.dart';
import '../../features/paralisacao/presentation/viewmodels/paralisacoes_view_model.dart';
import '../../features/privacidade/domain/entities/aviso_de_privacidade.dart';
import '../../features/privacidade/domain/usecases/buscar_aviso_pendente.dart';
import '../../features/privacidade/domain/usecases/carregar_aviso_de_privacidade.dart';
import '../../features/privacidade/domain/usecases/confirmar_leitura_do_aviso.dart';
import '../../features/privacidade/presentation/viewmodels/privacidade_view_model.dart';
import '../../features/registro/data/datasources/ditado_por_voz.dart';
import '../../features/registro/domain/entities/campos_do_registro.dart';
import '../../features/registro/presentation/viewmodels/editar_registro_view_model.dart';
import '../../features/registro/presentation/viewmodels/formulario_de_registro.dart';
import '../../features/registro/presentation/viewmodels/importar_atividade_view_model.dart';
import '../../features/relatorio/presentation/viewmodels/relatorio_form_view_model.dart';
import '../../features/relatorio/presentation/viewmodels/relatorio_view_model.dart';
import '../../features/sincronizacao/presentation/viewmodels/estado_do_envio_view_model.dart';
import '../../features/supervisor/data/datasources/relatorio_consolidado_pdf.dart';
import '../../features/supervisor/domain/entities/encarregado_da_equipe.dart';
import '../../features/supervisor/domain/usecases/baixar_fotos_do_consolidado.dart';
import '../../features/supervisor/domain/usecases/carregar_dia_da_equipe.dart';
import '../../features/supervisor/domain/usecases/registros_do_aparelho_no_dia.dart';
import '../../features/supervisor/presentation/viewmodels/mapa_avanco_view_model.dart';
import '../../features/supervisor/presentation/viewmodels/montar_equipe_view_model.dart';
import '../../features/supervisor/presentation/viewmodels/supervisor_view_model.dart';
import 'servicos.dart';

part 'fabrica_da_equipe.dart';
part 'fabrica_da_sessao.dart';
part 'fabrica_do_registro.dart';

class FabricaDeViewModels
    with _FabricaDaSessao, _FabricaDoRegistro, _FabricaDaEquipe {
  const FabricaDeViewModels(this._s);

  @override
  final Servicos _s;
}
