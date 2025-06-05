// lib/services/margen_coche_controller.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:game_project/screens/choque_juego_screen.dart';
import 'package:game_project/screens/juego_screen.dart';          //  ← necesitamos JuegoScreenState
import 'package:game_project/widgets/coche/coches_trafico.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MargenCocheController {
  MargenCocheController(this.context, this.setState);

  /* ---------- referencias ---------- */
  final BuildContext                            context;
  final void Function(VoidCallback fn)          setState;
  final CochesTrafico                           trafico = CochesTrafico();

  /* ---------- timers / subs ---------- */
  Timer?                    _timer;
  Timer?                    _tiempoJuego;
  Timer?                    _movimientoTimer;
  StreamSubscription?       _acelSub;

  /* ---------- estado ---------- */
  int    tiempoSobrevivido = 0;
  double posXRatio         = 0.5;
  double posYRatio         = 0.5;
  bool   _colisionDetectada = false;

  /* =======================  API PUBLICA  ======================= */
  void iniciarJuego() {
    trafico.iniciarTrafico(setState);

    // tiempo sobrevivido
    _tiempoJuego = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _mounted() ? setState(() => tiempoSobrevivido++) : null,
    );

    // inclinación dispositivo
    _acelSub = accelerometerEvents.listen((event) {
      if (!_mounted() || _colisionDetectada) return;
      setState(() {
        final nuevoX = posXRatio - event.x * 0.002;
        if (nuevoX >= 0.20 && nuevoX <= 0.75) posXRatio = nuevoX;
      });
    });

    // tráfico / colisiones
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

  /* ====================   COLISIONES   ==================== */
  void _verificarColision() {
    final media = MediaQuery.of(context).size;

    for (final coche in trafico.coches) {
      final anchoCoche = media.width  * 0.12;
      final altoCoche  = media.height * 0.10;
      final posXCoche  = coche['x']! + media.width * 0.15;

      final colX = posXRatio * media.width < posXCoche + anchoCoche &&
                   posXRatio * media.width + anchoCoche > posXCoche;

      final colY = posYRatio * media.height < coche['y']! + altoCoche &&
                   posYRatio * media.height + altoCoche > coche['y']!;

      if (colX && colY) {
        _onColision();
        break;
      }
    }
  }

  void _onColision() {
    if (_colisionDetectada) return;     // evita múltiples llamadas
    _colisionDetectada = true;

    trafico.dispose();
    _timer?.cancel();
    _tiempoJuego?.cancel();
    _movimientoTimer?.cancel();
    _acelSub?.cancel();

    if (!_mounted()) return;

    // obtener referencia al estado de JuegoScreen para detener animaciones
    final juegoState = context.findAncestorStateOfType<JuegoScreenState>();
    if (juegoState == null) {
      debugPrint('❌ JuegoScreenState no encontrado');
      return;
    }

    ChoqueJuegoScreen.mostrar(
      context,
      tiempoSobrevivido,
      juegoState.detenerJuego,   // pausa fondo/carretera
    );
  }

  /* ==================== util ==================== */
  bool _mounted() => context.mounted;
}