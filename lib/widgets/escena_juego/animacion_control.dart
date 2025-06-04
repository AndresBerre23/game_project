import 'dart:async';
import 'package:game_project/models/juego_modelo.dart';

class AnimacionControl {//la velocidad inicial se controla en juego_modelo.dart
  final MiJuego miJuego;
  Timer? _timer;
  Timer? _incrementoVelocidadTimer;

  AnimacionControl(this.miJuego);

  void startAnimation(Function callback) {
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {//cada 16ms actualiza la velocida
      callback();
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
  }
}