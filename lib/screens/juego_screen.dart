import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';

class MiJuego extends FlameGame {
  String fondoActual = 'assets/images/paisaje.svg';
  String carreteraActual = 'assets/images/calle.svg';
  double animationValue = 0;
  double velocidadMovimiento = 100;
  double factorIncrementoVelocidad = 5;
}

class JuegoScreen extends StatefulWidget {
  const JuegoScreen({super.key});

  @override
  _JuegoScreenState createState() => _JuegoScreenState();
}

class _JuegoScreenState extends State<JuegoScreen> {
  final MiJuego miJuego = MiJuego();
  Timer? _timer;
  Timer? _incrementoVelocidadTimer;
  bool imagenesCargadas = false; // 🔹 Nuevo estado para confirmar carga de imágenes

  @override
  void initState() {
    super.initState();
    _startAnimation();
    _startIncrementoVelocidad();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheImages(); // 🔹 Ahora se ejecuta aquí, evitando errores de contexto
  }

  void _precacheImages() async {
    await precacheImage(AssetImage(miJuego.fondoActual), context);
    await precacheImage(AssetImage(miJuego.carreteraActual), context);
    setState(() {
      imagenesCargadas = true; // 🔹 Ahora podemos mostrar la animación sin pantalla blanca
    });
  }

  void _startAnimation() {
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      setState(() {
        miJuego.animationValue += miJuego.velocidadMovimiento * 0.016;
        if (miJuego.animationValue > MediaQuery.of(context).size.height) {
          miJuego.animationValue -= MediaQuery.of(context).size.height;
        }
      });
    });
  }

  void _startIncrementoVelocidad() {
    _incrementoVelocidadTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        miJuego.velocidadMovimiento += miJuego.factorIncrementoVelocidad;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _incrementoVelocidadTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double anchoPantalla = MediaQuery.of(context).size.width;
    final double alturaPantalla = MediaQuery.of(context).size.height;

    return Scaffold(
      body: !imagenesCargadas // 🔹 Mantener fondo negro hasta que las imágenes estén listas
          ? Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            )
          : Stack(
              children: [
                // 🔹 Doble fondo para efecto infinito
                Positioned(
                  top: miJuego.animationValue - alturaPantalla,
                  left: 0,
                  width: anchoPantalla,
                  height: alturaPantalla,
                  child: Transform.scale(
                    scale: 2.6,
                    child: SvgPicture.asset(
                      miJuego.fondoActual,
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
                    scale: 2.6,
                    child: SvgPicture.asset(
                      miJuego.fondoActual,
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
                // 🔹 Doble carretera para efecto infinito
                Positioned(
                  top: miJuego.animationValue - alturaPantalla,
                  left: 0,
                  width: anchoPantalla,
                  height: alturaPantalla,
                  child: Transform.scale(
                    scale: 1.2,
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
                    scale: 1.2,
                    child: SvgPicture.asset(
                      miJuego.carreteraActual,
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}