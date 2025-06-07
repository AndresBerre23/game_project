import 'package:flutter/material.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/style/neon_text.dart'; // 🔥 Importando el efecto de texto neón
import 'package:game_project/widgets/style/componentes_neon.dart'; // 🔥 Botón con bordes neón

class ChoqueJuegoScreen {
  static void mostrar(
    BuildContext context,
    int tiempoSobrevivido,
    VoidCallback detenerJuego,
  ) {
    final colorNeon = Theme.of(context).primaryColor;

    detenerJuego(); // pausa fondo/carretera

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Evita cerrar con el botón atrás
          child: AlertDialog(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: colorNeon, width: 4), // 🔥 Borde neón animado
            ),
            title: NeonText(
              text: '🚗 ¡Perdiste! 🚧',
              fontSize: 30,
              textColor: const Color.fromARGB(255, 255, 255, 255),
              glowColor: Colors.redAccent, // 🔥 Efecto de brillo rojo
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeonText(
                  text: 'Tiempo: $tiempoSobrevivido s',
                  fontSize: 24,
                  textColor: Colors.white,
                  glowColor: colorNeon, // 💡 Brillo acorde al tema
                ),
                const SizedBox(height: 15),
                _AnimatedExplosionIcon(colorNeon: Colors.redAccent), // 🔥 Ícono de choque animado
              ],
            ),
            actions: [
              Center(
                child: NeonButtonBorder(
                  text: 'Volver a jugar',
                  fontSize: 20,
                  startColor: Colors.red, // Color inicial del borde neón
                  endColor: Colors.orange, // ⚡ Transición del color neón
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const JuegoScreen()),
                      (route) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Ícono animado de choque con efecto neón
class _AnimatedExplosionIcon extends StatefulWidget {
  final Color colorNeon;
  const _AnimatedExplosionIcon({required this.colorNeon});

  @override
  _AnimatedExplosionIconState createState() => _AnimatedExplosionIconState();
}

class _AnimatedExplosionIconState extends State<_AnimatedExplosionIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: -0.1,
      upperBound: 0.1,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + _controller.value,
          child: Icon(
            Icons.warning_amber_rounded,
            size: 50,
            color: widget.colorNeon,
          ),
        );
      },
    );
  }
}