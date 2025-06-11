import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:game_project/screens/splash_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/componentes_neon.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart'; // Llamamos al gradiente animado

class MenuSeleccionScreen extends StatefulWidget {
  const MenuSeleccionScreen({super.key});

  @override
  _MenuSeleccionScreenState createState() => _MenuSeleccionScreenState();
}

class _MenuSeleccionScreenState extends State<MenuSeleccionScreen> with SingleTickerProviderStateMixin {
  final List<String> coches = [
    'assets/images/coches/SuSuqui.png',
    'assets/images/coches/ferrari.png',
    'assets/images/coches/kia_sportage.png',
    'assets/images/coches/lambo_neon.png',
    'assets/images/coches/mazda.png',
    'assets/images/coches/alto.png',
    'assets/images/coches/lambo.png',
    'assets/images/coches/predeterminado.png',
  ];

  int cocheSeleccionado = 0;
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  late Animation<double> _arrowAnimation;

  @override
  void initState() {
    super.initState();

    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _arrowAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  void _cambiarCoche(bool siguiente) {
    setState(() {
      cocheSeleccionado = siguiente
          ? (cocheSeleccionado + 1) % coches.length
          : (cocheSeleccionado - 1 + coches.length) % coches.length;
          FlameAudio.play('next.mp3', volume: 0.8);

    });
  }

  void _seleccionarCoche() {
    FlameAudio.bgm.stop();
    FlameAudio.play('selected.mp3');
    FlameAudio.play('enciende.mp3');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JuegoScreen(cocheSeleccionado: coches[cocheSeleccionado]),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double anchoPantalla = MediaQuery.of(context).size.width;
    final double alturaPantalla = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.home, color: Colors.cyanAccent, size: anchoPantalla * 0.08),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => SplashScreen()),
            );
          },
        ),
        title: NeonText(
          text: "Seleccionar coche",
          fontSize: anchoPantalla * 0.07,
          textColor: Colors.white,
          glowColor: const Color.fromARGB(255, 0, 234, 255),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: GradienteAnimado()), // Aquí llamamos al fondo animado
          SafeArea(
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.velocity.pixelsPerSecond.dx > 0) {
                  _cambiarCoche(false);
                } else if (details.velocity.pixelsPerSecond.dx < 0) {
                  _cambiarCoche(true);
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _arrowAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _arrowAnimation.value,
                            child: IconButton(
                              icon: Icon(Icons.arrow_left, size: anchoPantalla * 0.14, color: Colors.cyanAccent),
                              onPressed: () => _cambiarCoche(false),
                            ),
                          );
                        },
                      ),
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _pulseAnimation.value,
                                  child: Image.asset(
                                    coches[cocheSeleccionado],
                                    width: anchoPantalla * 0.5,
                                    height: alturaPantalla * 0.35,
                                    fit: BoxFit.contain,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _arrowAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _arrowAnimation.value,
                            child: IconButton(
                              icon: Icon(Icons.arrow_right, size: anchoPantalla * 0.14, color: Colors.cyanAccent),
                              onPressed: () => _cambiarCoche(true),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const SizedBox(height: 30),
                  NeonButtonFull(
                    text: "Continuar",
                    fontSize: anchoPantalla * 0.06,
                    startColor: const Color.fromARGB(255, 0, 255, 251),
                    endColor: const Color.fromARGB(255, 85, 0, 255),
                    onPressed: _seleccionarCoche,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}