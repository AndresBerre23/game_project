import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_project/widgets/Coche/coche.dart';
import 'package:game_project/widgets/Coche/coches_trafico.dart';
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
  final CochesTrafico trafico = CochesTrafico();

  @override
  void initState() {
    super.initState();
    trafico.iniciarTrafico(setState);

    accelerometerEvents.listen((event) {
      setState(() {
        double nuevoX = posX - event.x * 0.6;
        double limiteIzquierdo = 10;
        double limiteDerecho = 260;

        if (nuevoX >= limiteIzquierdo && nuevoX <= limiteDerecho) {
          posX = nuevoX;
        }
      });
    });
  }

  void iniciarMovimiento(bool esAceleracion) {
  _timer?.cancel();
  _timer = Timer.periodic(Duration(milliseconds: 50), (timer) {
    setState(() {
      double nuevoY = posY + (esAceleracion ? -5 : 5);
      double limiteSuperior = 10;
      double limiteInferior = 620; // 🔹 Ajustamos el margen inferior para que el coche no baje tanto

      if (nuevoY >= limiteSuperior && nuevoY <= limiteInferior) {
        posY = nuevoY;
      }
    });
  });
}

  void detenerMovimiento() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    trafico.dispose();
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
          decoration: BoxDecoration(border: Border.all(color: Colors.grey, width: 3)),
          child: Stack(
            children: [
              Coche(posX: posX, posY: posY),
              ...trafico.coches.map((coche) => Positioned(
                    left: coche["x"],
                    top: coche["y"],
                    child: Container(width: 37, height: 70, color: Colors.red),
                  )),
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