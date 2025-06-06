import 'package:flutter/material.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/componentes_neon.dart';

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
      barrierDismissible: false, // evita cerrar tocando fuera
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // evita cerrar con botón atrás
          child: AlertDialog(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: colorNeon, width: 4), // 🔥 Borde neón más visible
            ),
            title: NeonText(
              text: '🚗 ¡Perdiste! 🚧',
              fontSize: 30,
              textColor: Colors.redAccent,
              glowColor: Colors.redAccent, // 🔥 Texto con efecto neón rojo
            ),
            content: NeonText(
              text: 'Tiempo: $tiempoSobrevivido s',
              fontSize: 24,
              textColor: Colors.white,
              glowColor: Colors.cyanAccent, // 🔥 Resaltar con neón azul
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              Center(
                child: NeonButtonBorder(
                  text: 'Volver a jugar',
                  fontSize: 20,
                  startColor: const Color.fromARGB(255, 0, 242, 56), // 🔥 Color inicial del borde neón
                  endColor: const Color.fromARGB(255, 255, 251, 0), // ⚡ Color final del borde neón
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