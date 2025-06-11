import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:game_project/models/usuario.dart'; // 🔥 Importamos la clase Usuario
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/screens/splash_screen.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/componentes_neon.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart';

class ChoqueJuegoScreen {
  static void mostrar(
    BuildContext context,
    int tiempoSobrevivido,
    VoidCallback detenerJuego,
    String cocheSeleccionado,
  ) async {
    final colorNeon = Theme.of(context).primaryColor;

    detenerJuego();
    FlameAudio.play('gameover.mp3');

    // 🔥 Cargar usuario y calcular monedas obtenidas
    Usuario usuario = await Usuario.cargarDatos();
    int monedasPorTiempo = (tiempoSobrevivido ~/ 60) * 100;
    int totalMonedas = usuario.monedas + monedasPorTiempo;

    usuario.sumarMonedas(monedasPorTiempo);
    await usuario.guardarDatos();

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: colorNeon, width: 4),
            ),
            contentPadding: EdgeInsets.zero,
            content: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  const Positioned.fill(child: GradienteAnimado()),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NeonText(
                          text: '🚗 ¡Perdiste! 🚧',
                          fontSize: fontSizeAdaptado(context) * 1.2, // 🔹 Ajuste dinámico del título
                          textColor: Colors.white,
                          glowColor: Colors.redAccent,
                        ),
                        const SizedBox(height: 10),
                        NeonText(
                          text: 'Tiempo: $tiempoSobrevivido s',
                          fontSize: fontSizeAdaptado(context),
                          textColor: Colors.white,
                          glowColor: colorNeon,
                        ),
                        const SizedBox(height: 10),

                        // 🔹 Monedas obtenidas con imagen
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/images/coin.png', width: 40, height: 40),
                            const SizedBox(width: 10),
                            NeonText(
                              text: 'Monedas obtenidas: $monedasPorTiempo',
                              fontSize: fontSizeAdaptado(context),
                              textColor: Colors.white,
                              glowColor: Colors.yellowAccent,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // 🔹 Total de monedas con imagen
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/images/coin.png', width: 40, height: 40),
                            const SizedBox(width: 10),
                            NeonText(
                              text: 'Total de monedas: $totalMonedas',
                              fontSize: fontSizeAdaptado(context),
                              textColor: Colors.white,
                              glowColor: Colors.greenAccent,
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        _AnimatedExplosionIcon(colorNeon: Colors.redAccent),
                        const SizedBox(height: 20),

                        // 🔹 Botones originales restaurados
                        Center(
                          child: Column(
                            children: [
                              NeonButtonBorder(
                                text: 'Volver a jugar',
                                fontSize: fontSizeAdaptado(context) * 0.8, // 🔹 Ajuste dinámico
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
                              const SizedBox(height: 10),
                              NeonButtonBorder(
                                text: 'Menú Principal',
                                fontSize: fontSizeAdaptado(context) * 0.8, // 🔹 Ajuste dinámico
                                startColor: const Color.fromARGB(255, 201, 1, 1),
                                endColor: Colors.purple,
                                onPressed: () {
                                  FlameAudio.play('selected.mp3');
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SplashScreen(),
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

// 🔹 Función para ajustar tamaño de fuente según la pantalla
double fontSizeAdaptado(BuildContext context) {
  return MediaQuery.of(context).size.width * 0.038; // 🔹 Ajuste dinámico basado en el ancho de pantalla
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