import 'dart:async';
import 'package:flutter/material.dart';
import 'package:game_project/screens/choque_juego_screen.dart';
import 'package:game_project/widgets/coche/coche.dart';
import 'package:game_project/widgets/coche/coches_trafico.dart';
import 'package:game_project/widgets/movimiento/boton_acelerar.dart';
import 'package:game_project/widgets/movimiento/boton_frenar.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MargenCoche extends StatefulWidget {
  const MargenCoche({super.key});

  @override
  _MargenCocheState createState() => _MargenCocheState();
}

class _MargenCocheState extends State<MargenCoche> {
  double posX = 125;
  double posY = 600;
  Timer? _timer;
  Timer? _tiempoJuego;
  Timer? _movimientoTimer;
  int tiempoSobrevivido = 0;
  final CochesTrafico trafico = CochesTrafico();

  @override
  void initState() {
    super.initState();
    trafico.iniciarTrafico(setState);

    _tiempoJuego = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          tiempoSobrevivido++;
        });
      }
    });

    accelerometerEvents.listen((event) {
      if (mounted) {
        setState(() {
          double nuevoX = posX - event.x * 0.6;
          double limiteIzquierdo = 10;
          double limiteDerecho = 260;

          if (nuevoX >= limiteIzquierdo && nuevoX <= limiteDerecho) {
            posX = nuevoX;
          }
        });
      }
    });

    // 🔹 Se verifica la colisión en cada movimiento del tráfico
    _movimientoTimer = Timer.periodic(Duration(milliseconds: 80), (timer) {
      if (mounted) {
        setState(() {
          trafico.actualizarMovimientoCoches();
          verificarColision(); // 🔹 Revisa si hay colisión en cada actualización
        });
      }
    });
  }

  void iniciarMovimiento(bool esAceleracion) {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      if (mounted) {
        setState(() {
          double nuevoY = posY + (esAceleracion ? -5 : 5);
          double limiteSuperior = 10;
          double limiteInferior = 620;

          if (nuevoY >= limiteSuperior && nuevoY <= limiteInferior) {
            posY = nuevoY;
          }
        });
      }
    });
  }

  void detenerMovimiento() {
    _timer?.cancel();
  }

  void verificarColision() {
    for (var coche in trafico.coches) {
      bool colisionX = (posX < coche["x"]! + 37) && (posX + 37 > coche["x"]!);
      bool colisionY = (posY < coche["y"]! + 70) && (posY + 70 > coche["y"]!);

      if (colisionX && colisionY) {
        trafico.dispose();
        _timer?.cancel();
        _tiempoJuego?.cancel();
        _movimientoTimer?.cancel(); // 🔹 Cancela también el timer de movimiento

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ChoqueJuegoScreen(tiempoSobrevivido: tiempoSobrevivido),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    trafico.dispose();
    _timer?.cancel();
    _tiempoJuego?.cancel();
    _movimientoTimer?.cancel(); // 🔹 Cancela el timer de movimiento
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 300,
          height: 700,
          // decoration: BoxDecoration(
          //   border: Border.all(color: Colors.grey, width: 3),
          // ),
          child: Stack(
            children: [
              ...trafico.coches.map((coche) => Positioned(
                    left: coche["x"],
                    top: coche["y"],
                    child: Container(width: 37, height: 70, color: Colors.red),
              )),
              Coche(posX: posX, posY: posY),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BotonFrenar(onPressStart: () => iniciarMovimiento(false), onPressEnd: detenerMovimiento),
            const SizedBox(width: 120),
            BotonAcelerar(onPressStart: () => iniciarMovimiento(true), onPressEnd: detenerMovimiento),
          ],
        ),
      ],
    );
  }
}