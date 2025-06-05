import 'dart:async';
import 'package:flutter/material.dart';
import 'package:game_project/widgets/Coche/coche.dart';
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

  @override
  void initState() {
    super.initState();

    accelerometerEvents.listen((AccelerometerEvent event) {
      setState(() {
        double nuevoX = posX - event.x * 3;

        if (nuevoX >= 0 && nuevoX <= 250) {
          posX = nuevoX;
        }
      });
    });
  }

  void iniciarMovimiento(bool esAceleracion) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        if (esAceleracion && posY > 50) {
          posY -= 5;
        } else if (!esAceleracion && posY < 650) {
          posY += 5;
        }
      });
    });
  }

  void detenerMovimiento() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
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
              Coche(posX: posX, posY: posY), // 🔹 Usamos el nuevo widget Coche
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