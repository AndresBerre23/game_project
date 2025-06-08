import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import para usar imágenes SVG
import 'dart:math'; // Import para usar valores de rotación
import 'package:game_project/services/margen%20controller/margen_coche_controller.dart';
import 'package:game_project/widgets/coche/coche.dart';
import 'package:game_project/widgets/movimiento/boton_acelerar.dart';
import 'package:game_project/widgets/movimiento/boton_frenar.dart';

class MargenCoche extends StatefulWidget {
  final String cocheSeleccionado; // 🔹 Recibe la imagen del coche seleccionado

  const MargenCoche({super.key, required this.cocheSeleccionado});

  @override
  _MargenCocheState createState() => _MargenCocheState();
}

class _MargenCocheState extends State<MargenCoche> {
  late MargenCocheController controller;
  bool juegoIniciado = false;

  @override
  void initState() {
    super.initState();
    // Se pasa el coche seleccionado al controller
    controller = MargenCocheController(context, setState, widget.cocheSeleccionado);
    iniciarJuego();
  }

  void iniciarJuego() {
    setState(() => juegoIniciado = true);
    controller.iniciarJuego();
  }

  @override
  void dispose() {
    if (juegoIniciado) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double anchoPantalla = MediaQuery.of(context).size.width;
    double alturaPantalla = MediaQuery.of(context).size.height;

    return Column(
      children: [
        SizedBox(
          width: anchoPantalla,
          height: alturaPantalla * 0.85,
          child: Center(
            child: Stack(
              children: [
                // Dibuja los coches de tráfico
                if (juegoIniciado)
                  ...controller.trafico.coches.map((coche) => Positioned(
                        left: coche["x"]! + (anchoPantalla * 0.132),
                        top: coche["y"],
                        child: coche["imagen"] != null
                            ? Transform.rotate(
                                angle: -pi / 2, // 🔹 Rotación de 90 grados positivos
                                child: SvgPicture.asset(
                                  coche["imagen"]!,
                                  width: coche["ancho"], // Mantiene el ancho del cuadro rojo
                                  height: coche["alto"], // Ajusta altura proporcionalmente
                                ),
                              )
                            : Container(
                                width: coche["ancho"],
                                height: coche["alto"],
                                color: Colors.red,
                              ),
                      )),
                // Dibuja las monedas que aparecen en el juego
                if (juegoIniciado)
                  ...controller.coins.map((coin) => Positioned(
                        left: coin["x"],
                        top: coin["y"],
                        child: Image.asset(
                          "assets/images/coin.png",
                          width: coin["width"],
                          height: coin["height"],
                        ),
                      )),
                // Dibuja el coche del usuario
                if (juegoIniciado)
                  Coche(
                    posX: controller.posXRatio * anchoPantalla,
                    posY: controller.posYRatio * alturaPantalla,
                    cocheImagen: widget.cocheSeleccionado, // 🔹 Usa el coche seleccionado
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (juegoIniciado)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              BotonFrenar(
                onPressStart: () => controller.iniciarMovimiento(false),
                onPressEnd: controller.detenerMovimiento,
              ),
              const SizedBox(width: 300),
              BotonAcelerar(
                onPressStart: () => controller.iniciarMovimiento(true),
                onPressEnd: controller.detenerMovimiento,
              ),
            ],
          ),
      ],
    );
  }
}