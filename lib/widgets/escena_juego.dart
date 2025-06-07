import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/material.dart';

class EscenaJuego extends StatelessWidget {
  final String fondoActual;

  const EscenaJuego({super.key, this.fondoActual = 'paisaje.svg'});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fondo (montaña y paisaje)
        Positioned.fill(
          child: SvgPicture.asset(
            'assets/images/$fondoActual',
            fit: BoxFit.cover,
          ),
        ),
        // Carretera, ajustada para coincidir con la montaña
        Positioned(
          top: MediaQuery.of(context).size.height * 0.00001,
          left: 10,
          right: 10,
          child: SvgPicture.asset(
            'assets/images/calle.svg',
            fit: BoxFit.contain, // Prueba contener la imagen en su espacio
          ),
        ),
      ],
    );
  }
}
