import 'dart:async';
import 'dart:math';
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
  Timer? _coinSpawnTimer; // Nuevo timer para aparición de coins
  StreamSubscription? _acelSub;

  int tiempoSobrevivido = 0;
  double posXRatio = 0.5;
  double posYRatio = 0.5;
  bool _colisionDetectada = false;

  final String cocheSeleccionado; // 🔹 Nuevo parámetro

  // Lista para almacenar las monedas activas en el juego
  List<Map<String, dynamic>> coins = [];

  MargenCocheController(this.context, this.setState, this.cocheSeleccionado);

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
        // Actualiza el movimiento de tráfico
        trafico.actualizarMovimientoCoches();

        // Actualiza la posición de las monedas
        final media = MediaQuery.of(context).size;
        final coinSpeed = media.height * 0.005; // Ajusta la velocidad según convenga
        for (var coin in coins) {
          coin["y"] = coin["y"] + coinSpeed;
        }
        // Elimina las monedas que han salido de la pantalla
        coins.removeWhere((coin) => coin["y"] > media.height);

        _verificarColision();
      });
    });

    // Nuevo timer: cada 30 segundos aparece una moneda
    _coinSpawnTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _spawnCoin();
    });
  }

  // Función para generar una nueva moneda
  void _spawnCoin() {
  final media = MediaQuery.of(context).size;
  final double coinWidth = media.width * 0.1;
  final double coinHeight = media.height * 0.1;
  final double minX = media.width * 0.2;
  final double maxX = media.width * 0.8 - coinWidth;
  
  double randomX;
  bool posicionValida;

  // 🔹 Evitar que las monedas aparezcan sobre los coches
  do {
    posicionValida = true;
    randomX = minX + (maxX - minX) * Random().nextDouble();

    for (var coche in trafico.coches) {
      final double cocheX = coche["x"]! + media.width * 0.22;
      final double cocheWidth = media.width * 0.12;

      if ((randomX >= cocheX && randomX <= cocheX + cocheWidth) || 
          (randomX + coinWidth >= cocheX && randomX + coinWidth <= cocheX + cocheWidth)) {
        posicionValida = false;
        break;
      }
    }
  } while (!posicionValida);

  // 🔹 Solo agrega la moneda si el espacio está libre
  coins.add({
    "x": randomX,
    "y": -coinHeight,
    "width": coinWidth,
    "height": coinHeight,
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
    _coinSpawnTimer?.cancel();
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

    // Verificar colisión con coches de tráfico
    for (final coche in trafico.coches) {
      final anchoCoche = media.width * 0.12;
      final altoCoche = media.height * 0.10;
      final posXCoche = coche['x']! + media.width * 0.22;
      final posYCoche = coche['y']!;

      final hitboxCocheTrafico =
          Rect.fromLTWH(posXCoche, posYCoche, anchoCoche, altoCoche);

      if (hitboxUsuario.overlaps(hitboxCocheTrafico)) {
        _onColision();
        return; // Detenemos la verificación adicional
      }

      trafico.setHitbox(hitboxCocheTrafico);
    }

    // Verificar colisión con monedas
    List<Map<String, dynamic>> coinsToRemove = [];
    for (final coin in coins) {
      Rect hitboxCoin = Rect.fromLTWH(
        coin["x"],
        coin["y"],
        coin["width"],
        coin["height"],
      );
      if (hitboxUsuario.overlaps(hitboxCoin)) {
        coinsToRemove.add(coin);
        // Incrementa 300 monedas en el contador del juego
        final juegoState = context.findAncestorStateOfType<JuegoScreenState>();
        juegoState?.incrementCoins(300);
      }
    }
    coins.removeWhere((coin) => coinsToRemove.contains(coin));
  }

  void _onColision() {
    if (_colisionDetectada) return;
    _colisionDetectada = true;

    trafico.dispose();
    _timer?.cancel();
    _tiempoJuego?.cancel();
    _movimientoTimer?.cancel();
    _coinSpawnTimer?.cancel();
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