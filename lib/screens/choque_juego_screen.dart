import 'package:flutter/material.dart';
import 'package:game_project/screens/juego_screen.dart';

class ChoqueJuegoScreen extends StatelessWidget {
  final int tiempoSobrevivido;

  const ChoqueJuegoScreen({super.key, required this.tiempoSobrevivido});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '🚗 ¡Choque! 🚧',
              style: TextStyle(
                color: Colors.red,
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Tiempo sobrevivido: $tiempoSobrevivido segundos',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => JuegoScreen(),
                  ), // 🔹 Reinicia el juego
                  (route) =>
                      false, // 🔹 Elimina todas las pantallas anteriores del historial
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Volver a jugar',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
