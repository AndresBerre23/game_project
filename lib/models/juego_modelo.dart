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

class MiJuego {
  String fondoActual = 'assets/images/paisaje.svg';
  String carreteraActual = 'assets/images/calle.svg';
  double animationValue = 0;
  double velocidadMovimiento = 200;
  double factorIncrementoVelocidad = 2;

  final JuegoModelo modeloJuego = JuegoModelo();

  List<Map<String, double>> cochesTrafico = [];

  Random random = Random();

  void generarCocheTrafico() {
    int carril = random.nextInt(3); // Carriles: 0, 1, 2
    double anchoCarril = 300 / 3;
    double posX = carril * anchoCarril + (anchoCarril / 2);
    cochesTrafico.add({"x": posX, "y": -100});
  }

  void actualizarMovimientoCoches() {
    for (int i = cochesTrafico.length - 1; i >= 0; i--) {
      cochesTrafico[i]["y"] = (cochesTrafico[i]["y"] ?? -100) + 3;

      if ((cochesTrafico[i]["y"] ?? 0) > 700) {
        cochesTrafico.removeAt(i);
      }
    }
  }
}
