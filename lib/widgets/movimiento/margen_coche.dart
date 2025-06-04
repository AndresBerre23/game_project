import 'package:flutter/material.dart';

class MargenCoche extends StatefulWidget {
  const MargenCoche({super.key});

  @override
  _MargenCocheState createState() => _MargenCocheState();
}

class _MargenCocheState extends State<MargenCoche> {
  double posX = 50;
  double posY = 50;

  void moverCoche(double dx, double dy) {
    setState(() {
      double nuevoX = posX + dx;
      double nuevoY = posY + dy;

      // Permitir movimiento dentro de todo el cuadro grande
      if (nuevoX >= 0 && nuevoX <= 250) { // 300 (ancho cuadro grande) - 50 (ancho cuadro azul)
        posX = nuevoX;
      }
      if (nuevoY >= 0 && nuevoY <= 650) { // 700 (alto cuadro grande) - 50 (alto cuadro azul)
        posY = nuevoY;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 700,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 3),
      ),
      child: Stack(
        children: [
          Positioned(
            left: posX,
            top: posY,
            child: GestureDetector(
              onPanUpdate: (details) {
                moverCoche(details.delta.dx, details.delta.dy);
              },
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue, width: 3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}