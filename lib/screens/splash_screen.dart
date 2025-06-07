import 'package:flutter/material.dart';
import 'package:game_project/widgets/dialogo_actualizacion.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/style/neon_text.dart';// 🔥 Importando el diálogo neón

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _imageSlideAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _pulseAnimation;
  
  final String versionActual = "1.1.0"; // 🚀 Cambia esto por la versión actual de la app

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    _imageSlideAnimation = Tween<Offset>(
      begin: const Offset(-1.5, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.fastEaseInToSlowEaseOut),
    );

    _textSlideAnimation = Tween<Offset>(
      begin: const Offset(1.5, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.fastEaseInToSlowEaseOut),
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(seconds: 4), () {
      _verificarActualizacion(); // 🔥 Verifica actualización antes de avanzar
    });
  }

  Future<void> _verificarActualizacion() async {
    final response = await http.get(
      Uri.parse('https://raw.githubusercontent.com/AndresBerre23/game_project/main/version.json'),
    );

    if (response.statusCode == 200) {
      final datos = jsonDecode(response.body);
      final nuevaVersion = datos['version'];

      if (nuevaVersion != versionActual) { // 🚀 Si hay una nueva versión, bloquea avance
        _mostrarDialogoActualizacion(datos['mensaje'], datos['url']);
        return;
      }
    }

    _navegarAlJuego(); // ✅ Avanza si la versión es correcta
  }

  void _mostrarDialogoActualizacion(String mensaje, String url) {
    DialogoActualizacion.mostrar(context, mensaje, url); // 🔥 Llamando al diálogo con efectos neón
  }

  void _navegarAlJuego() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const JuegoScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.black],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Center(
            child: ScaleTransition(
              scale: _pulseAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SlideTransition(
                    position: _imageSlideAnimation,
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 150,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SlideTransition(
                    position: _textSlideAnimation,
                    child: NeonText(
                      text: "NiTRON",
                      fontSize: 32,
                      textColor: Colors.white,
                      glowColor: Colors.cyanAccent,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SlideTransition(
                    position: _textSlideAnimation,
                    child: NeonText(
                      text: "Cargando...",
                      fontSize: 24,
                      textColor: Colors.white,
                      glowColor: Colors.pinkAccent,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(color: Colors.cyanAccent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}