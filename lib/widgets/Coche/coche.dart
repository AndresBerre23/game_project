import 'package:flutter/material.dart';

class Coche extends StatelessWidget {
  final double posX;
  final double posY;
  final String cocheImagen;

  const Coche({super.key, required this.posX, required this.posY, required this.cocheImagen});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: posX,
      top: posY,
      child: Image.asset(cocheImagen, width: 50*1.1, height: 100*1.1),
    );
  }
}