import 'dart:io';

import 'package:flutter/material.dart';

// Sobre o preview: flash e troca de câmera em cima; a última foto e o
// disparo embaixo. Os ícones giram com o celular ([giro]).
class ControlesDaCamera extends StatelessWidget {
  final double giro;
  final IconData iconeDoFlash;
  final VoidCallback aoTrocarFlash;
  // null com uma câmera só.
  final VoidCallback? aoTrocarCamera;
  final bool emPaisagem;
  final bool processando;
  final String? ultimaFoto;
  final VoidCallback aoFotografar;
  final VoidCallback aoVerFotos;

  const ControlesDaCamera({
    super.key,
    required this.giro,
    required this.iconeDoFlash,
    required this.aoTrocarFlash,
    required this.aoTrocarCamera,
    required this.emPaisagem,
    required this.processando,
    required this.ultimaFoto,
    required this.aoFotografar,
    required this.aoVerFotos,
  });

  @override
  Widget build(BuildContext context) {
    final trocarCamera = aoTrocarCamera;
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _botaoIcone(iconeDoFlash, aoTrocarFlash),
                if (trocarCamera != null)
                  _botaoIcone(Icons.cameraswitch, trocarCamera),
              ],
            ),
          ),
        ),
        const Spacer(),
        if (!emPaisagem) _avisoGirarCelular(),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _miniatura(),
                _botaoCaptura(),
                const SizedBox(width: 88),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _avisoGirarCelular() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.screen_rotation, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('Gire o celular na horizontal para fotografar',
                style: TextStyle(color: Colors.white, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _botaoIcone(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.black45,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: AnimatedRotation(
          turns: giro,
          duration: const Duration(milliseconds: 300),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget _botaoCaptura() {
    final habilitado = !processando && emPaisagem;
    return GestureDetector(
      onTap: habilitado ? aoFotografar : null,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          color: Colors.white.withValues(alpha: emPaisagem ? 0.15 : 0.05),
        ),
        child: processando
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
            : Icon(Icons.circle,
                color: Colors.white.withValues(alpha: emPaisagem ? 1 : 0.3),
                size: 52),
      ),
    );
  }

  Widget _miniatura() {
    final foto = ultimaFoto;
    if (foto == null) return const SizedBox(width: 88);
    return GestureDetector(
      onTap: aoVerFotos,
      child: Container(
        width: 56,
        height: 56,
        margin: const EdgeInsets.only(right: 32),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 2),
          borderRadius: BorderRadius.circular(8),
          image: DecorationImage(
            image: FileImage(File(foto)),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

// Selo no topo enquanto há fotos sendo carimbadas em segundo plano.
class SeloDeFotosEmFundo extends StatelessWidget {
  final int quantidade;

  const SeloDeFotosEmFundo({super.key, required this.quantidade});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    quantidade == 1
                        ? 'Processando 1 foto…'
                        : 'Processando $quantidade fotos…',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Bloqueia os controles enquanto a foto é capturada.
class CamadaDeCaptura extends StatelessWidget {
  const CamadaDeCaptura({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AbsorbPointer(
        child: Container(
          color: const Color.fromARGB(110, 0, 0, 0),
          alignment: Alignment.center,
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
