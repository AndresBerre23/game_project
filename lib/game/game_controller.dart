// import 'package:flame/game.dart';

// class MiJuego extends FlameGame {
//   String fondoActual = 'paisaje.svg'; // 🔹 Define el fondo inicial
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