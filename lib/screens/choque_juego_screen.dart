import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/screens/splash_screen.dart'; // 🔥 Importamos el Menú Principal
import 'package:game_project/widgets/style/neon_text.dart'; 
import 'package:game_project/widgets/style/componentes_neon.dart'; 
import 'package:game_project/widgets/style/gradiente_animado.dart'; 

class ChoqueJuegoScreen {
  static void mostrar(    
    BuildContext context,
    int tiempoSobrevivido,
    VoidCallback detenerJuego,
    String cocheSeleccionado,
  ) {
    final colorNeon = Theme.of(context).primaryColor;

    detenerJuego(); // 🔹 Pausa fondo/carretera

    FlameAudio.play('gameover.mp3');

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // 🔹 Evita cerrar con el botón atrás
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: colorNeon, width: 4), // 🔥 Borde neón animado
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
                          text: '🚗 ¡Perdiste! 🚧',
                          fontSize: 30,
                          textColor: Colors.white,
                          glowColor: Colors.redAccent, 
                        ),
                        const SizedBox(height: 10),
                        NeonText(
                          text: 'Tiempo: $tiempoSobrevivido s',
                          fontSize: 24,
                          textColor: Colors.white,
                          glowColor: colorNeon, 
                        ),
                        const SizedBox(height: 15),
                        _AnimatedExplosionIcon(colorNeon: Colors.redAccent), 
                        const SizedBox(height: 20),
                        Center(
                          child: Column(
                            children: [
                              NeonButtonBorder(
                                text: 'Volver a jugar',
                                fontSize: 20,
                                startColor: const Color.fromARGB(255, 35, 186, 1),
                                endColor: Colors.orange, 
                                onPressed: () {
                                  FlameAudio.play('selected.mp3');
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => JuegoScreen(cocheSeleccionado: cocheSeleccionado), 
                                    ),
                                    (route) => false,
                                  );
                                },
                              ),
                              const SizedBox(height: 10), // Espaciado entre botones
                              NeonButtonBorder(
                                text: 'Menú Principal',
                                fontSize: 20,
                                startColor: const Color.fromARGB(255, 201, 1, 1), 
                                endColor: Colors.purple, 
                                onPressed: () {
                                  FlameAudio.play('selected.mp3');
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SplashScreen(), // 🔥 Vuelve al menú principal
                                    ),
                                    (route) => false,
                                  );
                                },
                              ),
                            ],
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

// 🔹 Ícono animado de choque con efecto neón
class _AnimatedExplosionIcon extends StatefulWidget {
  final Color colorNeon;
  const _AnimatedExplosionIcon({required this.colorNeon});

  @override
  _AnimatedExplosionIconState createState() => _AnimatedExplosionIconState();
}

class _AnimatedExplosionIconState extends State<_AnimatedExplosionIcon> with SingleTickerProviderStateMixin {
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