import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:game_project/widgets/style/componentes_neon.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart'; // 🔥 Importamos el fondo animado

class DialogoInicioGiro {
  static void mostrar(BuildContext context, VoidCallback onClose) {
    showDialog(
      context: context,
      barrierColor: const Color.fromARGB(132, 0, 0, 0).withOpacity(0.8),
      barrierDismissible: false, // 👈 evita cerrar tocando fuera
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // 👈 evita cerrar con botón atrás
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: Color.fromARGB(255, 139, 24, 255), width: 4), // 🔥 Borde neon animado
            ),
            contentPadding: EdgeInsets.zero, // Evita espacios internos en el fondo
            content: ClipRRect(
              borderRadius: BorderRadius.circular(15), // Recorta el fondo dentro del borde
              child: Stack(
                children: [
                  const Positioned.fill(child: GradienteAnimado()), // 🔥 Fondo animado integrado
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NeonText(
                          text: "¡Bienvenido!",
                          fontSize: 24,
                          textColor: Colors.white,
                          glowColor: Colors.cyanAccent,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Dirige el coche inclinando tu teléfono.\nEvita los obstáculos y llega lo más lejos posible.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        const SizedBox(height: 15),
                        _AnimatedPhoneIcon(colorNeon: Colors.cyanAccent), // 🔥 Ícono con efecto neon
                        const SizedBox(height: 20),
                        Center(
                          child: NeonButtonBorder(
                            text: "¡Empezar!",
                            fontSize: 20,
                            startColor: const Color.fromARGB(255, 0, 208, 0), // 🔥 Color inicial del borde neon
                            endColor: const Color.fromARGB(255, 155, 152, 1), // ⚡ Color final del borde neon
                            onPressed: () {
                              FlameAudio.play('selected.mp3');
                              Navigator.pop(context);
                              onClose(); // 🔥 Inicia el juego después de cerrar el diálogo
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Ícono animado con efecto neón
class _AnimatedPhoneIcon extends StatefulWidget {
  final Color colorNeon;
  const _AnimatedPhoneIcon({required this.colorNeon});

  @override
  _AnimatedPhoneIconState createState() => _AnimatedPhoneIconState();
}

class _AnimatedPhoneIconState extends State<_AnimatedPhoneIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: -0.3,
      upperBound: 0.3,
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
        return Transform.rotate(
          angle: _controller.value,
          child: Icon(
            Icons.phone_android,
            size: 50,
            color: widget.colorNeon,
          ),
        );
      },
    );
  }
}