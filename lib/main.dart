import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:game_project/game/game_controller.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool showGame = false;

  @override
  void initState() {
    super.initState();
    // Mostrar el juego después de 3 segundos de splash
    Timer(const Duration(seconds: 3), () {
      setState(() {
        showGame = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: showGame ? GameScreen() : SplashScreen(),
      ),
    );
  }
}

// 🔹 Pantalla de inicio (Splash)
class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: SvgPicture.asset(
            'assets/images/splash.svg', // Asegúrate de tener esta imagen en tu carpeta assets
            fit: BoxFit.cover,
          ),
        ),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Bienvenido al Juego",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),
              const CircularProgressIndicator(), // Indicador de carga
            ],
          ),
        ),
      ],
    );
  }
}

// 🔹 Pantalla del juego con animación infinita
class GameScreen extends StatelessWidget {
  final miJuego = MiJuego();

  @override
  Widget build(BuildContext context) {
    return GameWidget(
      game: miJuego,
      overlayBuilderMap: {
        'background': (BuildContext context, MiJuego game) {
          return Stack(
            children: [
              // 🔹 Fondo en movimiento infinito
              Positioned(
                top: game.animationValue,
                left: 0,
                right: 0,
                child: SvgPicture.asset(
                  'assets/images/${game.fondoActual}',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: game.animationValue - MediaQuery.of(context).size.height,
                left: 0,
                right: 0,
                child: SvgPicture.asset(
                  'assets/images/${game.fondoActual}',
                  fit: BoxFit.cover,
                ),
              ),
              // 🔹 Carretera sobre el paisaje en bucle infinito
              Positioned(
                top: game.animationValue,
                left: 0,
                right: 0,
                child: SvgPicture.asset(
                  'assets/images/calle.svg',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: game.animationValue - MediaQuery.of(context).size.height,
                left: 0,
                right: 0,
                child: SvgPicture.asset(
                  'assets/images/calle.svg',
                  fit: BoxFit.cover,
                ),
              ),
            ],
          );
        },
      },
      initialActiveOverlays: const ['background'],
    );
  }
}