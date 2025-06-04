import 'package:flutter/material.dart';
import 'package:game_project/screens/splash_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/screens/game_over_screen.dart';
import 'package:game_project/game/game_controller.dart';

class AppRouter {
  static const String splash = '/splash';
  static const String juego = '/juego';
  static const String gameOver = '/game_over';

  static MiJuego miJuego = MiJuego();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => SplashScreen(miJuego));
      case juego:
        return MaterialPageRoute(builder: (_) => const JuegoScreen());
      case gameOver:
        return MaterialPageRoute(builder: (_) => const GameOverScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Ruta desconocida: ${settings.name}')),
          ),
        );
    }
  }
}