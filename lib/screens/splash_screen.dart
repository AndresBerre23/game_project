import 'package:flutter/material.dart';
import 'package:game_project/game/game_controller.dart';

class SplashScreen extends StatelessWidget {
  final MiJuego game;

  const SplashScreen(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Correle Chico',
              style: TextStyle(fontSize: 32, color: Colors.white),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                game.overlays.remove('splash'); // Oculta el splash y empieza el juego
              },
              child: const Text('Iniciar Juego'),
            ),
          ],
        ),
      ),
    );
  }
}