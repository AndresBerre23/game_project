import 'package:flame/game.dart';
import 'dart:math';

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
    this.intervaloSpawnObstaculo = 2.0,
    this.intervaloSpawnMoneda = 1.5,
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
  double velocidadMovimiento = 200; // Velocidad inicial
  double factorIncrementoVelocidad = 2;

  // 🔹 Instancia de JuegoModelo para manejar el estado del juego
  final JuegoModelo modeloJuego = JuegoModelo();

  // 🔹 Lista de coches de tráfico
  List<Map<String, double>> cochesTrafico = [];

  Random random = Random();

  // 🔹 Método para generar coches de tráfico aleatoriamente
  void generarCocheTrafico() {
  int carril = random.nextInt(3); // 🔹 Genera un número entre 0 y 2
  double anchoCarril = 300 / 3; // 🔹 Divide el ancho total en 3 carriles
  double posX = carril * anchoCarril + (anchoCarril / 2) - 0; // 🔹 Ajustamos 10 píxeles más a la izquierda
  cochesTrafico.add({"x": posX, "y": -100}); // 🔹 Aparece fuera de la pantalla
}


  // 🔹 Método para actualizar el movimiento de los coches de tráfico
  void actualizarMovimientoCoches() {
    for (int i = cochesTrafico.length - 1; i >= 0; i--) {
      cochesTrafico[i]["y"] = (cochesTrafico[i]["y"] ?? -100) + 3; // 🔹 Baja más lento

      if ((cochesTrafico[i]["y"] ?? 0) > 700) {
        cochesTrafico.removeAt(i); // 🔹 Desaparece cuando sale de pantalla
      }
    }
  }
}