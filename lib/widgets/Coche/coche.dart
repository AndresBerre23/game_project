import 'package:flutter/material.dart';

class Coche extends StatelessWidget {
  final double posX;
  final double posY;

  const Coche({super.key, required this.posX, required this.posY});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: posX,
      top: posY,
      child: Image.asset(
        'assets/images/coche.png', // 🔹 Ruta de la imagen
        width: 37,
        height: 70,
      ),
    );
  }
}