import 'dart:async';
import 'package:flutter/material.dart';
import 'package:game_project/screens/choque_juego_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/coche/coches_trafico.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MargenCocheController {
  MargenCocheController(this.context, this.setState);

  final BuildContext context;
  final void Function(VoidCallback fn) setState;

  // Se utiliza la clase que generan los coches de tráfico.
  final CochesTrafico trafico = CochesTrafico();

  Timer? _timer;
  Timer? _tiempoJuego;
  Timer? _movimientoTimer;
  // (Opcional) Si usas acelerómetro, podrías guardar la suscripción.
  // StreamSubscription? _acelSub;

  int tiempoSobrevivido = 0;
  double posXRatio = 0.5;
  double posYRatio = 0.5;

  // ---------------------- API del Juego ----------------------

  void iniciarJuego() {
    trafico.iniciarTrafico((fn) => setState(fn));

    _tiempoJuego = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_mounted()) setState(() => tiempoSobrevivido++);
    });

    // Inicia la lectura del acelerómetro para mover el coche (opcional).
    accelerometerEvents.listen((event) {
      if (!_mounted()) return;
      setState(() {
        final nuevoX = posXRatio - event.x * 0.002;
        if (nuevoX >= 0.2 && nuevoX <= 0.72) posXRatio = nuevoX;
      });
    });

    _movimientoTimer =
        Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (!_mounted()) return;
      setState(() {
        trafico.actualizarMovimientoCoches();
        _verificarColision();
      });
    });
  }

  void iniciarMovimiento(bool acelerar) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!_mounted()) return;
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
    // _acelSub?.cancel();
  }

  bool _mounted() => context.mounted;

  // ---------------------- DETECCIÓN DE COLISIÓN ----------------------

  void _verificarColision() {
    final media = MediaQuery.of(context).size;

    // Estos valores son los que se usan para renderizar el SVG en el widget,
    // pero se ha rotado 90° (con Transform.rotate), de modo que:
    // - El ancho visual (effectiveWidth) es el valor originalmente asignado a "height":
    final double effectiveWidth = media.height * 0.037;
    // - El alto visual (effectiveHeight) es el valor originalmente asignado a "width":
    final double effectiveHeight = media.width * 0.068;

    // Recorremos la lista de coches de tráfico.
    for (final coche in trafico.coches) {
      // La posición del coche se calcula agregando al valor "x" un offset:
      final double posXCoche = (coche["x"] as double) + (media.width * 0.15);
      final double posYCoche = coche["y"] as double;

      // La detección de colisión se realizará comparando rectángulos.
      // Suponemos que el coche jugador se dibuja en:
      final double jugadorX = posXRatio * media.width;
      final double jugadorY = posYRatio * media.height;

      // Usamos los mismos valores efectivos para ambos.
      final bool colisionX = (jugadorX < posXCoche + effectiveWidth) &&
                             (jugadorX + effectiveWidth > posXCoche);
      final bool colisionY = (jugadorY < posYCoche + effectiveHeight) &&
                             (jugadorY + effectiveHeight > posYCoche);

      if (colisionX && colisionY) {
        _onColision();
        break;
      }
    }
  }

  void _onColision() {
    trafico.dispose();
    _timer?.cancel();
    _tiempoJuego?.cancel();
    _movimientoTimer?.cancel();
    
    if (_mounted()) {
      final juegoState = context.findAncestorStateOfType<JuegoScreenState>();
      if (juegoState != null) {
        // Se envían los tres parámetros: context, tiempoSobrevivido y la función para detener el juego.
        ChoqueJuegoScreen.mostrar(context, tiempoSobrevivido, juegoState.detenerJuego);
      } else {
        debugPrint('❌ No se encontró el JuegoScreenState');
      }
    }
  }
}