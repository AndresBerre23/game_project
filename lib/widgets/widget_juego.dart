// import 'package:flutter/material.dart';
// import 'package:flame/game.dart';

// class MiJuego extends FlameGame {
//   String fondoActual = 'calle.svg'; // 🔹 Define el fondo inicial
//   double animationValue = 0; // 🔹 Posición inicial para la animación
//   final double velocidadMovimiento = 100; // 🔹 Velocidad de desplazamiento del fondo

//   @override
//   void update(double dt) {
//     super.update(dt);

//     // 🔹 Mueve la imagen hacia abajo continuamente (para futuras animaciones)
//     animationValue += velocidadMovimiento * dt;

//     // 🔹 Resetea la posición para un efecto de bucle
//     if (animationValue > size.y) {
//       animationValue = 0;
//     }
//   }
// }

// class WidgetJuego extends StatelessWidget {
//   const WidgetJuego({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final miJuego = MiJuego();

//     return Scaffold(
//       body: Container(
//         color: Colors.blue, // 🔹 Fondo azul de prueba
//         child: GameWidget(game: miJuego), // 🔹 Se mantiene `GameWidget` con `MiJuego`
//       ),
//     );
//   }
// }