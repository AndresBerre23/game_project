import 'package:flutter/material.dart';
import 'package:game_project/screens/juego_screen.dart';

class ChoqueJuegoScreen {
  static void mostrar(
    BuildContext context,
    int tiempoSobrevivido,
    VoidCallback detenerJuego,
  ) {
    final colorNeon = Theme.of(context).primaryColor;

    detenerJuego();   // pausa fondo/carretera

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: colorNeon, width: 2),
          ),
          title: const Text(
            '🚗 ¡Perdiste! 🚧',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red, fontSize: 30, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Tiempo: $tiempoSobrevivido s',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 24),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Colors.red, width: 2),
                ),
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const JuegoScreen()),
                  (route) => false,
                );
              },
              child: const Text('Volver a jugar', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
          ],
        );
      },
    );
  }
}