import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:game_project/models/juego_modelo.dart';

class FondoAnimado extends StatelessWidget {
  final MiJuego miJuego;
  final double anchoPantalla;
  final double alturaPantalla;

  const FondoAnimado({
    super.key,
    required this.miJuego,
    required this.anchoPantalla,
    required this.alturaPantalla,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 🔹 Primera imagen (Fondo visible)
        Positioned(
          top: miJuego.animationValue % alturaPantalla - alturaPantalla,
          left: 0,
          width: anchoPantalla,
          height: alturaPantalla,
          child: Transform.scale(
            scale: 2.6, // 🔹 Zoom aumentado a 2.6
            child: SvgPicture.asset(
              miJuego.fondoActual,
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
        // 🔹 Segunda imagen (Aparece justo cuando la primera sale)
        Positioned(
          top: miJuego.animationValue % alturaPantalla,
          left: 0,
          width: anchoPantalla,
          height: alturaPantalla,
          child: Transform.scale(
            scale: 2.6, // 🔹 Zoom aumentado a 2.6
            child: SvgPicture.asset(
              miJuego.fondoActual,
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
      ],
    );
  }
}