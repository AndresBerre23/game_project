import 'dart:async';
import 'package:game_project/models/juego_modelo.dart';

class AnimacionControl {
  final MiJuego miJuego;
  Timer? _timer;
  Timer? _incrementoVelocidadTimer;
  Timer? _trafficTimer; // 🔹 Nuevo temporizador para tráfico

  AnimacionControl(this.miJuego);

  void startAnimation(Function callback) {
    _timer = Timer.periodic(const Duration(milliseconds: 15), (timer) {
      callback(); // 🔹 Coche principal se actualiza cada 15ms
    });

    _trafficTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      callback(); // 🔹 Coches de tráfico se actualizan cada 30ms
    });
  }

  void startIncrementoVelocidad(Function callback) {
    _incrementoVelocidadTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) {
      callback();
    });
  }

  void dispose() {
    _timer?.cancel();
    _incrementoVelocidadTimer?.cancel();
    _trafficTimer?.cancel();
  }

  void startTrafficAnimation(Function callback) {
  _trafficTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
    callback(); // 🔹 Coche de tráfico se mueve más lento
  });
}

}