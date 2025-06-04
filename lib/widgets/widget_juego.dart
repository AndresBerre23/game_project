import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:game_project/game/game_controller.dart';
import 'package:flutter_svg/flutter_svg.dart';

class WidgetJuego extends StatelessWidget {
  const WidgetJuego({super.key});

  @override
  Widget build(BuildContext context) {
    final miJuego = MiJuego();
    final double anchoPantalla = MediaQuery.of(context).size.width;
    final double alturaPantalla = MediaQuery.of(context).size.height;

    return Container(
      color: Colors.black, // 🔹 Fondo negro para evitar bordes blancos
      child: Stack(
        alignment: Alignment.center, // 🔹 Centra elementos correctamente
        children: [
          GameWidget(game: miJuego),
          // 🔹 Fondo del paisaje cubriendo toda la pantalla
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/images/paisaje.svg',
              fit: BoxFit.cover, // 🔹 Ajuste para cubrir toda la pantalla
            ),
          ),
          // 🔹 Carretera sobre el paisaje, centrada y con tamaño ajustado
          Positioned(
            top: alturaPantalla / 2 - (alturaPantalla * 0.15), // 🔹 Ajuste en eje vertical
            left: anchoPantalla / 2 - (anchoPantalla * 0.15), // 🔹 Centrado horizontalmente
            width: anchoPantalla * 0.3, // 🔹 Ocupa un tercio del ancho
            child: SvgPicture.asset(
              'assets/images/calle.svg',
              fit: BoxFit.fitWidth, // 🔹 Ajuste sin modificar altura
            ),
          ),
        ],
      ),
    );
  }
}