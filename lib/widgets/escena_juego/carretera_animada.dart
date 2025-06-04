import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:game_project/models/juego_modelo.dart';

class CarreteraAnimada extends StatelessWidget {
  final MiJuego miJuego;
  final double anchoPantalla;
  final double alturaPantalla;

  const CarreteraAnimada({
    super.key,
    required this.miJuego,
    required this.anchoPantalla,
    required this.alturaPantalla,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: miJuego.animationValue - alturaPantalla,
          left: 0,
          width: anchoPantalla,
          height: alturaPantalla,
          child: Transform.scale(
            scale: 1.5, // 🔹 Aumento del tamaño en 0.5
            child: SvgPicture.asset(
              miJuego.carreteraActual,
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
        Positioned(
          top: miJuego.animationValue,
          left: 0,
          width: anchoPantalla,
          height: alturaPantalla,
          child: Transform.scale(
            scale: 1.5, // 🔹 Aumento del tamaño en 0.5
            child: SvgPicture.asset(
              miJuego.carreteraActual,
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
      ],
    );
  }
}