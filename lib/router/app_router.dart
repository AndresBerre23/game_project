import 'package:flutter/material.dart';
import 'package:game_project/screens/splash_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/screens/game_over_screen.dart';

class AppRouter {
  static const String splash = '/splash';
  static const String juego = '/juego';
  static const String gameOver = '/game_over';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => SplashScreen());

      case juego:
        if (settings.arguments is String) { // 🔹 Verifica que se pasó el coche correctamente
          final cocheSeleccionado = settings.arguments as String;
          return MaterialPageRoute(builder: (_) => JuegoScreen(cocheSeleccionado: cocheSeleccionado));
        }
        return _errorRoute(settings.name, "Falta el coche seleccionado en la navegación");

      case gameOver:
        return MaterialPageRoute(builder: (_) => const GameOverScreen());

      default:
        return _errorRoute(settings.name, "Ruta desconocida");
    }
  }

  static Route<dynamic> _errorRoute(String? ruta, String mensaje) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        body: Center(child: Text('Error en ruta "$ruta": $mensaje')),
      ),
    );
  }
}