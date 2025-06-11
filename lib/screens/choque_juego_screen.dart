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
                          text: '🚧 ¡Perdiste! 🚧',
                          fontSize: fontSizeAdaptado(context) * 1.6,
                          textColor: Colors.white,
                          glowColor: Colors.redAccent,
                        ),
                        const SizedBox(height: 10),
                        NeonText(
                          text: 'Tiempo: $tiempoSobrevivido s',
                          fontSize: fontSizeAdaptado(context) * 1.2,
                          textColor: Colors.white,
                          glowColor: colorNeon,
                        ),
                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/coin.png',
                              width: 40,
                              height: 40,
                            ),
                            const SizedBox(width: 10),
                            NeonText(
                              text: 'Obtenidas: $monedasPorTiempo',
                              fontSize: fontSizeAdaptado(context) * 1.3,
                              textColor: Colors.white,
                              glowColor: Colors.yellowAccent,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/coin.png',
                              width: 40,
                              height: 40,
                            ),
                            const SizedBox(width: 10),
                            NeonText(
                              text: 'Total: $totalMonedas',
                              fontSize: fontSizeAdaptado(context) * 1.3,
                              textColor: Colors.white,
                              glowColor: const Color.fromARGB(255, 68, 255, 0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        const SizedBox(height: 20),

                        Center(
                          child: Column(
                            children: [
                              NeonButtonBorder(
                                text: 'Volver a jugar',
                                fontSize: fontSizeAdaptado(context) * 0.8,
                                startColor: const Color.fromARGB(
                                  255,
                                  35,
                                  186,
                                  1,
                                ),
                                endColor: Colors.orange,
                                onPressed: () {
                                  FlameAudio.play('selected.mp3');
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => JuegoScreen(
                                            cocheSeleccionado:
                                                cocheSeleccionado,
                                          ),
                                    ),
                                    (route) => false,
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              NeonButtonBorder(
                                text: 'Menú Principal',
                                fontSize: fontSizeAdaptado(context) * 0.8,
                                startColor: const Color.fromARGB(
                                  255,
                                  201,
                                  1,
                                  1,
                                ),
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

double fontSizeAdaptado(BuildContext context) {
  return MediaQuery.of(context).size.width * 0.038;
}
