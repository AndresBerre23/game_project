import 'package:flutter/material.dart';

class GameOverScreen extends StatelessWidget {
  final int segundosJugados;
  final int monedasRecogidas;

  const GameOverScreen({
    super.key,
    this.segundosJugados = 0,
    this.monedasRecogidas = 0,
  });

  @override
  Widget build(BuildContext context) {
    int minutos = segundosJugados ~/ 60;
    int bonus = minutos * 1000;
    int totalMonedas = monedasRecogidas + bonus;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tiempo: $segundosJugados s', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 12),
            Text('Monedas: $monedasRecogidas', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 12),
            Text('Bonus ($minutos min): $bonus', style: Theme.of(context).textTheme.bodyMedium),
            Divider(color: Colors.white70, thickness: 1),
            Text('Total: $totalMonedas', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, 'splash'),
              child: Text('Jugar de nuevo'),
            ),
          ],
        ),
      ),
    );
  }
}