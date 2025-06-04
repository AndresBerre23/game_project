import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MiJuego extends FlameGame {
  String fondoActual = 'assets/images/paisaje.svg'; // 🔹 Fondo base
  double animationValue = 0;
  final double velocidadMovimiento = 100;

  @override
  void update(double dt) {
    super.update(dt);
    animationValue += velocidadMovimiento * dt;
    if (animationValue > size.y) {
      animationValue = 0;
    }
  }
}

class JuegoScreen extends StatefulWidget {
  const JuegoScreen({super.key});

  @override
  _JuegoScreenState createState() => _JuegoScreenState();
}

class _JuegoScreenState extends State<JuegoScreen> {
  bool mostrarMensaje = true;
  final MiJuego miJuego = MiJuego();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        mostrarMensaje = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final double anchoPantalla = MediaQuery.of(context).size.width;
    final double alturaPantalla = MediaQuery.of(context).size.height;

    return Scaffold(
      body: mostrarMensaje
          ? const Center(
              child: Text(
                "Cargando pantalla...",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            )
          : Stack(
              children: [
                // 🔹 Fondo del paisaje
                Positioned.fill(
                  child: SvgPicture.asset(
                    miJuego.fondoActual,
                    fit: BoxFit.cover,
                    placeholderBuilder: (BuildContext context) => const Center(
                      child: Text(
                        "No se pudo cargar el fondo",
                        style: TextStyle(color: Colors.red, fontSize: 20),
                      ),
                    ),
                  ),
                ),
                // 🔹 Carretera centrada sobre el fondo, con tamaño duplicado
                Align(
                  alignment: Alignment.center,
                  child: Positioned(
                    top: alturaPantalla / 2 - (alturaPantalla * 0.3), // 🔹 Ajuste para centrar
                    left: anchoPantalla / 2 - (anchoPantalla * 0.3), // 🔹 Ajuste para centrar
                    width: anchoPantalla * 0.8, // 🔹 Duplicamos el tamaño (antes era 0.3)
                    height: alturaPantalla * 0.8, // 🔹 Duplicamos el tamaño (antes era 0.3)
                    child: SvgPicture.asset(
                      'assets/images/calle.svg',
                      fit: BoxFit.contain, // 🔹 Ajuste para evitar cortes
                      alignment: Alignment.center, // 🔹 Centrado correcto
                      placeholderBuilder: (BuildContext context) => const Center(
                        child: Text(
                          "No se pudo cargar la carretera",
                          style: TextStyle(color: Colors.red, fontSize: 20),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}