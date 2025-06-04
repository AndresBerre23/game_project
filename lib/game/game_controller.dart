import 'package:flame/game.dart';

class MiJuego extends FlameGame {
  String fondoActual = 'paisaje.svg'; // Define el fondo inicial del juego
  double animationValue = 0; // Posición inicial de desplazamiento
  final double velocidadMovimiento = 100; // Velocidad de desplazamiento

  @override
  void update(double dt) {
    super.update(dt);

    // Mueve la imagen hacia abajo continuamente
    animationValue += velocidadMovimiento * dt;

    // Si la imagen ha salido de la pantalla, la reseteamos para un efecto de bucle
    if (animationValue > size.y) {
      animationValue = 0;
    }
  }
}