// import '../models/juego_modelo.dart';
// import '../models/obstaculo_modelo.dart';
// import '../models/moneda_modelo.dart';

// class ServicioJuego {
//   final JuegoModelo modeloJuego;
//   final List<ObstaculoModelo> obstaculos = [];
//   final List<MonedaModelo> monedas = [];

//   ServicioJuego() : modeloJuego = JuegoModelo();

//   // Resetea o inicializa el juego
//   void iniciarJuego() {
//     modeloJuego.puntaje = 0;
//     modeloJuego.segundosJugados = 0;
//     modeloJuego.monedasRecogidas = 0;
//     modeloJuego.gameOver = false;
//     obstaculos.clear();
//     monedas.clear();
//   }

//   // Añade un nuevo obstáculo
//   void agregarObstaculo(ObstaculoModelo obstaculo) {
//     obstaculos.add(obstaculo);
//   }

//   // Añade una nueva moneda
//   void agregarMoneda(MonedaModelo moneda) {
//     monedas.add(moneda);
//   }

//   // Elimina obstáculos que ya pasaron por la pantalla
//   void limpiarObstaculos() {
//     obstaculos.removeWhere((obstaculo) => obstaculo.posicionY > 800);
//   }

//   // Elimina monedas que ya pasaron por la pantalla
//   void limpiarMonedas() {
//     monedas.removeWhere((moneda) => moneda.posicionY > 800);
//   }

//   // Actualiza estado de juego: tiempo, obstáculos y puntaje
//   void actualizar(double deltaSegundos) {
//     if (modeloJuego.gameOver) return;

//     // 1) Actualiza el tiempo jugado
//     modeloJuego.segundosJugados += deltaSegundos.round();

//     // 2) Aumenta dificultad: más obstáculos con el tiempo
//     modeloJuego.intervaloSpawnObstaculo =
//         (modeloJuego.intervaloSpawnObstaculo - deltaSegundos * 0.01).clamp(0.5, 2.0);
//     modeloJuego.intervaloSpawnMoneda =
//         (modeloJuego.intervaloSpawnMoneda - deltaSegundos * 0.01).clamp(0.3, 1.5);

//     // 3) Detectar colisiones con obstáculos
//     for (ObstaculoModelo obstaculo in obstaculos) {
//       if (_detectarColision(obstaculo)) {
//         modeloJuego.gameOver = true;
//         return;
//       }
//     }

//     // 4) Detectar si el personaje recolecta una moneda
//     for (MonedaModelo moneda in monedas) {
//       if (_detectarColision(moneda)) {
//         modeloJuego.monedasRecogidas++;
//         monedas.remove(moneda);
//       }
//     }

//     // 5) Limpiar elementos que ya salieron de la pantalla
//     limpiarObstaculos();
//     limpiarMonedas();
//   }

//   // Detección de colisión
//   bool _detectarColision(dynamic elemento) {
//     // Ejemplo básico de detección de colisión en el mismo carril
//     return modeloJuego.carrilActual == elemento.carril &&
//         elemento.posicionY > 600 && elemento.posicionY < 650; // Ajustar según tamaño
//   }

//   // Calcula el puntaje final después del game over
//   int calcularPuntajeFinal() {
//     int minutos = modeloJuego.segundosJugados ~/ 60;
//     int bonus = minutos * 1000;
//     return modeloJuego.monedasRecogidas + bonus;
//   }
// }