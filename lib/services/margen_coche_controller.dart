import 'dart:async';
import 'package:flutter/material.dart';
import 'package:game_project/screens/choque_juego_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/coche/coches_trafico.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MargenCocheController {
  final BuildContext context;
  final void Function(VoidCallback fn) setState;
  final CochesTrafico trafico = CochesTrafico();

  Timer? _timer;
  Timer? _tiempoJuego;
  Timer? _movimientoTimer;
  StreamSubscription? _acelSub;

  int tiempoSobrevivido = 0;
  double posXRatio = 0.5;
  double posYRatio = 0.5;
  bool _colisionDetectada = false;

  final String cocheSeleccionado; // 🔹 Nuevo parámetro

  MargenCocheController(this.context, this.setState, this.cocheSeleccionado); // 🔹 Agregar coche seleccionado

  void iniciarJuego() {
    trafico.iniciarTrafico(setState, context); // Se envía 'context' para cálculos correctos

    _tiempoJuego = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _mounted() ? setState(() => tiempoSobrevivido++) : null,
    );

    _acelSub = accelerometerEvents.listen((event) {
      if (!_mounted() || _colisionDetectada) return;
      setState(() {
        final nuevoX = posXRatio - event.x * 0.002;
        if (nuevoX >= 0.20 && nuevoX <= 0.7) posXRatio = nuevoX;
      });
    });

    _movimientoTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!_mounted() || _colisionDetectada) return;
      setState(() {
        trafico.actualizarMovimientoCoches();
        _verificarColision();
      });
    });
  }

  void iniciarMovimiento(bool acelerar) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!_mounted() || _colisionDetectada) return;
      setState(() {
        final nuevoY = posYRatio + (acelerar ? -0.008 : 0.008);
        if (nuevoY >= 0.25 && nuevoY <= 0.75) posYRatio = nuevoY;
      });
    });
  }

  void detenerMovimiento() => _timer?.cancel();

  void dispose() {
    trafico.dispose();
    _timer?.cancel();
    _tiempoJuego?.cancel();
    _movimientoTimer?.cancel();
    _acelSub?.cancel();
  }

  void _verificarColision() {
  final media = MediaQuery.of(context).size;

  // 🔹 Tamaño dinámico del coche del usuario basado en la pantalla
  final anchoUsuario = media.width * 0.12;
  final altoUsuario = media.height * 0.10;

  final hitboxUsuario = Rect.fromLTWH(
    posXRatio * media.width, 
    posYRatio * media.height, 
    anchoUsuario, 
    altoUsuario,
  );

  for (final coche in trafico.coches) {
    final anchoCoche = media.width * 0.12;
    final altoCoche = media.height * 0.10;
    final posXCoche = coche['x']! + media.width * 0.22;
    final posYCoche = coche['y']!;

    final hitboxCocheTrafico = Rect.fromLTWH(posXCoche, posYCoche, anchoCoche, altoCoche);

    // 🔹 Verificar si hay colisión con el coche del usuario
    if (hitboxUsuario.overlaps(hitboxCocheTrafico)) {
      _onColision();
      break;
    }

    trafico.setHitbox(hitboxCocheTrafico);
  }
}

  void _onColision() {
    if (_colisionDetectada) return;
    _colisionDetectada = true;

    trafico.dispose();
    _timer?.cancel();
    _tiempoJuego?.cancel();
    _movimientoTimer?.cancel();
    _acelSub?.cancel();

    if (!_mounted()) return;

    final juegoState = context.findAncestorStateOfType<JuegoScreenState>();
    if (juegoState == null) {
      debugPrint('❌ JuegoScreenState no encontrado');
      return;
    }

    // 🔹 Ahora pasamos el coche seleccionado a ChoqueJuegoScreen
    ChoqueJuegoScreen.mostrar(
      context,
      tiempoSobrevivido,
      juegoState.detenerJuego,
      cocheSeleccionado, // 🔹 Pasar el coche actual
    );
  }

  bool _mounted() => context.mounted;
}