import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../../app/composicao/fabrica_de_view_models.dart';
import '../../../../core/widgets/galeria_imagens_page.dart';
import '../../data/datasources/gravacao_da_foto.dart';
import '../viewmodels/camera_view_model.dart';
import '../widgets/controles_da_camera.dart';
import '../widgets/mini_mapa_da_foto.dart';

class CameraPage extends StatelessWidget {
  final List<CameraDescription> cameras;

  // Registro dono das fotos. Sem ele, [aoSalvarFoto] decide onde guardar.
  final int? registroId;

  // Destino da foto já carimbada, no lugar do registro (ex.: paralisação).
  final SalvarFoto? aoSalvarFoto;

  final String trecho;
  final String kmtrecho;
  final String estacaInicial;
  final String estacaFinal;
  final String via;
  final String descricao;
  final String servNotavel;
  final String servNotavelDetalhes;

  const CameraPage({
    super.key,
    required this.cameras,
    this.registroId,
    this.aoSalvarFoto,
    required this.trecho,
    required this.kmtrecho,
    required this.estacaInicial,
    required this.estacaFinal,
    required this.via,
    required this.descricao,
    required this.servNotavel,
    required this.servNotavelDetalhes,
  }) : assert(registroId != null || aoSalvarFoto != null);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => context.read<FabricaDeViewModels>().camera(
            registroId: registroId,
            aoSalvarFoto: aoSalvarFoto,
            textos: TextosDoCarimbo(
              trecho: trecho,
              kmtrecho: kmtrecho,
              estacaInicial: estacaInicial,
              estacaFinal: estacaFinal,
              via: via,
              descricao: descricao,
              servNotavel: servNotavel,
              servNotavelDetalhes: servNotavelDetalhes,
            ),
          ),
      child: CameraView(cameras: cameras, descricao: descricao),
    );
  }
}

class CameraView extends StatefulWidget {
  final List<CameraDescription> cameras;

  // Título da galeria das fotos já tiradas.
  final String descricao;

  const CameraView({super.key, required this.cameras, required this.descricao});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  late final _vm = context.read<CameraViewModel>();
  late CameraController _controller;
  late Future<void> _initFuture;
  int _cameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  double _zoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  double _baseZoom = 1.0;
  final _miniMapa = MiniMapaDaFoto();

  // Rotação dos ícones detectada pelo acelerômetro (0.25 = 90°, -0.25 = -90°).
  double _iconTurns = 0.0;
  StreamSubscription<AccelerometerEvent>? _orientacaoSub;

  @override
  void initState() {
    super.initState();
    // Trava o layout em portrait; os ícones giram individualmente pelo sensor.
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _inicializarCamera(_cameraIndex);
    _orientacaoSub = accelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen(_atualizarOrientacao);
  }

  // Orientação física pelo acelerômetro (a tela fica travada).
  void _atualizarOrientacao(AccelerometerEvent e) {
    double turns;
    if (e.x.abs() > e.y.abs() + 2) {
      // Deitado: X > 0 gira o ícone 90° horário; X < 0, anti-horário.
      turns = e.x > 0 ? 0.25 : -0.25;
    } else if (e.y.abs() > e.x.abs() + 2) {
      // Em pé: Y > 0 normal; Y < 0, de cabeça para baixo.
      turns = e.y > 0 ? 0.0 : 0.5;
    } else {
      return; // Diagonal: mantém orientação atual.
    }
    if (turns != _iconTurns && mounted) {
      setState(() => _iconTurns = turns);
      // Sincroniza já, e não no disparo: evita o preview piscar na foto.
      if (_controller.value.isInitialized) {
        _controller.lockCaptureOrientation(_turnsParaOrientacao(turns));
      }
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _orientacaoSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _inicializarCamera(int index) async {
    // 1080p: a original fica guardada e é a que o painel mostra sem carimbo.
    final controller =
        CameraController(widget.cameras[index], ResolutionPreset.veryHigh);
    _controller = controller;
    _initFuture = controller.initialize();
    await _initFuture;
    _minZoom = await controller.getMinZoomLevel();
    _maxZoom = await controller.getMaxZoomLevel();
    await controller.setFlashMode(_flashMode);
    await controller.lockCaptureOrientation(_turnsParaOrientacao(_iconTurns));
    if (mounted) setState(() {});
  }

  Future<void> _trocarCamera() async {
    if (widget.cameras.length < 2) return;
    final novoIndex = (_cameraIndex + 1) % widget.cameras.length;
    await _controller.dispose();
    setState(() {
      _cameraIndex = novoIndex;
      _zoom = 1.0;
    });
    await _inicializarCamera(novoIndex);
  }

  Future<void> _toggleFlash() async {
    final modos = [FlashMode.off, FlashMode.auto, FlashMode.always];
    final proximo = modos[(modos.indexOf(_flashMode) + 1) % modos.length];
    await _controller.setFlashMode(proximo);
    setState(() => _flashMode = proximo);
  }

  IconData get _flashIcon {
    switch (_flashMode) {
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.auto:
        return Icons.flash_auto;
      default:
        return Icons.flash_off;
    }
  }

  // Só fotografa com o celular na horizontal (pelo acelerômetro).
  bool get _emPaisagem => _iconTurns == 0.25 || _iconTurns == -0.25;

  // Rotação do ícone → DeviceOrientation, para o EXIF da foto sair certo.
  DeviceOrientation _turnsParaOrientacao(double turns) {
    if (turns == 0.25) return DeviceOrientation.landscapeLeft;
    if (turns == -0.25) return DeviceOrientation.landscapeRight;
    if (turns == 0.5) return DeviceOrientation.portraitDown;
    return DeviceOrientation.portraitUp;
  }

  Future<void> _tirarFoto() async {
    if (!_emPaisagem) return;
    await _vm.fotografar(
      capturar: () async {
        await _initFuture;
        return (await _controller.takePicture()).path;
      },
      capturarMiniMapa: _miniMapa.capturar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CameraViewModel>();
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return Stack(
            children: [
              // Minimapa fora da tela: é capturado, mas nunca aparece.
              _miniMapa.foraDaTela(vm.centroDoMiniMapa),
              _buildPreview(),
              ControlesDaCamera(
                giro: _iconTurns,
                iconeDoFlash: _flashIcon,
                aoTrocarFlash: _toggleFlash,
                aoTrocarCamera:
                    widget.cameras.length > 1 ? _trocarCamera : null,
                emPaisagem: _emPaisagem,
                processando: vm.processando,
                ultimaFoto: vm.ultimaFoto,
                aoFotografar: _tirarFoto,
                aoVerFotos: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GaleriaImagensPage(
                        fotos: vm.fotos, descricao: widget.descricao),
                  ),
                ),
              ),
              if (vm.processandoEmFundo > 0)
                SeloDeFotosEmFundo(quantidade: vm.processandoEmFundo),
              if (vm.processando) const CamadaDeCaptura(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPreview() {
    final size = _controller.value.previewSize!;
    // buildPreview(), e não CameraPreview: este gira o visor ao inclinar o
    // celular. A orientação travada vale só para a foto salva.
    return GestureDetector(
      onScaleStart: (_) => _baseZoom = _zoom,
      onScaleUpdate: (details) async {
        final novoZoom = (_baseZoom * details.scale).clamp(_minZoom, _maxZoom);
        await _controller.setZoomLevel(novoZoom);
        setState(() => _zoom = novoZoom);
      },
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.height,
            height: size.width,
            child: _controller.buildPreview(),
          ),
        ),
      ),
    );
  }
}
