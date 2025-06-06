import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:game_project/screens/choque_juego_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/coche/coches_trafico.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MargenCocheController {
  MargenCocheController(this.context, this.setState);

  final BuildContext context;
  final void Function(VoidCallback fn) setState;

  // Se utiliza la clase que genera los coches de tráfico.
  final CochesTrafico trafico = CochesTrafico();

  Timer? _timer;
  Timer? _tiempoJuego;
  Timer? _movimientoTimer;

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

    // Se reduce el intervalo de verificación a 30ms para mejorar detección de colisión.
    _movimientoTimer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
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
  }

  bool _mounted() => context.mounted;

  // ---------------------- DETECCIÓN DE COLISIÓN ----------------------

  void _verificarColision() {
    final media = MediaQuery.of(context).size;

    // Se amplía la zona de colisión para mejorar la detección.
    final double effectiveWidth = media.height * 0.04;  // Ajustado
    final double effectiveHeight = media.width * 0.05;  // Ajustado

    for (final coche in trafico.coches) {
      // ✅ Verifica que coche["y"] no sea null y convierte a double si es necesario.
      double rawY = coche["y"] ?? 0;
      if (coche["y"] is int) rawY = (coche["y"] as int).toDouble();

      // ✅ Se ajusta la altura para una mejor alineación.
      final double posXCoche = coche["x"] as double;
      final double posYCoche = rawY + 10;  // Corrección en la altura

      final double jugadorX = posXRatio * media.width;
      final double jugadorY = posYRatio * media.height;

      // Mensajes de depuración para verificar coordenadas en consola.
      debugPrint('Jugador: ($jugadorX, $jugadorY) - Coche enemigo: ($posXCoche, $posYCoche)');

      // ✅ Método basado en distancia Euclidiana para detección de colisión.
      final double centroJugadorX = jugadorX + effectiveWidth / 2;
      final double centroJugadorY = jugadorY + effectiveHeight / 2;
      final double centroCocheX = posXCoche + effectiveWidth / 2;
      final double centroCocheY = posYCoche + effectiveHeight / 2;

      final double distancia = sqrt(
        pow(centroJugadorX - centroCocheX, 2) + pow(centroJugadorY - centroCocheY, 2)
      );

      if (distancia < (effectiveWidth * 0.8)) { // Factor ajustado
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