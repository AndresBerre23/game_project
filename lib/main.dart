import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 🔹 Importar SystemChrome
import 'package:game_project/screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 Bloquear la orientación solo en vertical
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    // 🔹 Mantener la pantalla activa
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(), // 🔹 Solo carga `SplashScreen`
    );
  }
}