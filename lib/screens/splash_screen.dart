import 'package:flutter/material.dart';
import 'package:game_project/screens/menu_seleccion_screen.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart'; 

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

  @override
  void initState() {
    super.initState();

    // Reproducir música de fondo
    FlameAudio.bgm.play('MusicaFondo.mp3', volume: 1);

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
      _iniciarTransicion();
    });
  }

  void _iniciarTransicion() {
    setState(() {
      _controller.reverse().then((_) => _verificarFecha());
    });
  }

  void _verificarFecha() {
    DateTime fechaActual = DateTime.now();
    DateTime fechaLimite = DateTime(2025, 6, 9);

    if (fechaActual.isBefore(fechaLimite)) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const MenuSeleccionScreen(),
        ),
      );
    }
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
          Positioned.fill(child: const GradienteAnimado()), // Aquí usamos el nuevo widget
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