import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const NitronApp());
}

class NitronApp extends StatelessWidget {
  const NitronApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NiTRON',
      debugShowCheckedModeBanner: false,
      theme: temaNitron,
      home: const SplashScreen(),
    );
  }
}

/// Transición con fundido para todas las pantallas.
Route<T> rutaFundido<T>(Widget pantalla) => PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => pantalla,
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    );
