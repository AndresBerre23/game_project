import 'package:flutter/material.dart';
import 'package:game_project/screens/juego_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Después de 3 segundos, inicia `JuegoScreen`
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const JuegoScreen()), // 🔹 Ahora llama a JuegoScreen
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // 🔹 Mantiene fondo negro
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔹 Imagen de Dom Toretto como portada
            Image.asset(
              'assets/images/Dom_Toretto.png', 
              height: 150,
            ),
            const SizedBox(height: 20),
            // 🔹 Texto de carga
            const Text(
              "Cargando Juego...",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            // 🔹 Indicador de carga
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}