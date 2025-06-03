import 'package:flutter/material.dart';
import 'package:game_project/screens/splash_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/screens/game_over_screen.dart';

// Clase para gestionar las rutas
class AppRouter {
  static const String splash = 'splash';
  static const String juego = 'juego';
  static const String gameOver = 'game_over';

  static Map<String, WidgetBuilder> routes = {
    splash: (_) => SplashScreen(),
    juego: (_) => JuegoScreen(),
    gameOver: (_) => GameOverScreen(),
  };
}