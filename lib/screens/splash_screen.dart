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
    Future.delayed(const Duration(seconds: 1), () {
      _verificarFecha(); // 🔹 Verifica la fecha antes de abrir el juego
    });
  }

  void _verificarFecha() {
    DateTime fechaActual = DateTime.now();
    DateTime fechaLimite = DateTime(2025, 6, 9); // 🔹 Fecha límite 09/06/2025

    if (fechaActual.isBefore(fechaLimite)) {
      // 🔹 Si la fecha es válida, abre el juego
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const JuegoScreen()),
      );
    } else {
      // 🔹 Si la fecha ha pasado, muestra un mensaje de actualización
      _mostrarDialogoActualizacion();
    }
  }

  void _mostrarDialogoActualizacion() {
  showDialog(
    context: context,
    barrierDismissible: false, // 🔹 El usuario NO puede cerrar el diálogo tocando fuera
    builder: (context) {
      return AlertDialog(
        title: const Text("Actualización requerida"),
        content: const Text(
          "Hay una nueva actualización disponible. Contacta al desarrollador para obtener la última versión.",
        ),
        actions: [
          // 🔹 NO se añade ningún botón para cerrar el diálogo
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/Dom_Toretto.png',
              height: 150,
            ),
            const SizedBox(height: 20),
            const Text(
              "Si manejas, no conduzcas",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const Text(
              "Cargando Juego...",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}