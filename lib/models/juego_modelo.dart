import 'package:flame/game.dart';

class JuegoModelo {
  int puntaje;
  int segundosJugados;
  int monedasRecogidas;
  bool gameOver;
  int carrilActual;

  // Ajustes de dificultad dinámica
  double intervaloSpawnObstaculo;
  double intervaloSpawnMoneda;

  JuegoModelo({
    this.puntaje = 0,
    this.segundosJugados = 0,
    this.monedasRecogidas = 0,
    this.gameOver = false,
    this.carrilActual = 1,
    this.intervaloSpawnObstaculo = 2.0, // Obstáculos aparecen cada 2s (ajustable)
    this.intervaloSpawnMoneda = 1.5, // Monedas aparecen cada 1.5s (ajustable)
  });

  // Método para reiniciar el estado del juego
  void reiniciar() {
    puntaje = 0;
    segundosJugados = 0;
    monedasRecogidas = 0;
    gameOver = false;
    carrilActual = 1;
    intervaloSpawnObstaculo = 2.0;
    intervaloSpawnMoneda = 1.5;
  }
}

class MiJuego extends FlameGame {
  String fondoActual = 'assets/images/paisaje.svg';
  String carreteraActual = 'assets/images/calle.svg';
  double animationValue = 0;
  double velocidadMovimiento = 200;//velocida inicial
  double factorIncrementoVelocidad = 2;

  // 🔹 Instancia de JuegoModelo para manejar el estado del juego
  final JuegoModelo modeloJuego = JuegoModelo();
}