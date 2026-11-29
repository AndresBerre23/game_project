import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/catalogo.dart';
import '../data/progreso.dart';
import '../main.dart';
import '../servicios/audio.dart';
import '../tema.dart';
import 'menu_screen.dart';

/// Splash único: arranca con el logo en el mismo sitio que el splash nativo (negro + logo),
/// lo "enciende" como un tubo de neón, escribe NiTRON letra a letra y precarga todo de verdad.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..forward();
  bool _listo = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final minimo = Future.delayed(const Duration(milliseconds: 2000));
    await Progreso.i.cargar();
    if (!mounted) return;
    await Future.wait([
      precacheImage(const AssetImage('assets/images/logo.webp'), context),
      precacheImage(const AssetImage('assets/images/moneda.webp'), context),
      for (final c in catalogoCoches) precacheImage(AssetImage('assets/images/${c.asset}'), context),
      Audio.precargar(),
    ]);
    await minimo;
    if (!mounted) return;
    setState(() => _listo = true);
    await Future.delayed(const Duration(milliseconds: 250));
    if (mounted) Navigator.of(context).pushReplacement(rutaFundido(const MenuScreen()));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Parpadeo de tubo de neón que se enciende.
  double _encendido(double t) {
    if (t < .08) return .15;
    if (t < .12) return .9;
    if (t < .16) return .25;
    if (t < .22) return 1;
    if (t < .25) return .5;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    const titulo = 'NiTRON';
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedOpacity(
        opacity: _listo ? 0 : 1,
        duration: const Duration(milliseconds: 250),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final luz = _encendido(t);
            final letras = ((t - .3) / .45 * titulo.length).clamp(0, titulo.length).floor();
            final barrido = ((t - .55) / .4).clamp(0.0, 1.0);
            return SizedBox.expand(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Halo
                  Opacity(
                    opacity: luz * .8,
                    child: Container(width: 320, height: 320, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0x88FF2BD6), Color(0x00000000)]))),
                  ),
                  // Logo: mismo tamaño y posición que el splash nativo (centrado, 192 dp)
                  Opacity(opacity: luz, child: Image.asset('assets/images/logo.webp', width: 192, height: 192)),
                  Positioned(
                    top: MediaQuery.of(context).size.height / 2 + 112,
                    child: Column(
                      children: [
                        ShaderMask(
                          shaderCallback: (r) => LinearGradient(colors: const [Colors.white, Neon.cian, Colors.white], stops: [max(0, barrido - .15), barrido, min(1, barrido + .15)]).createShader(r),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < titulo.length; i++)
                                AnimatedOpacity(
                                  opacity: i < letras ? 1 : 0,
                                  duration: const Duration(milliseconds: 120),
                                  child: Text(
                                    titulo[i],
                                    style: const TextStyle(
                                      fontSize: 46,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 6,
                                      shadows: [Shadow(color: Neon.magenta, blurRadius: 16), Shadow(color: Neon.cian, blurRadius: 34)],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Opacity(
                          opacity: ((t - .7) / .3).clamp(0.0, 1.0),
                          child: Container(
                            width: 140,
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: Neon.degradado,
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [BoxShadow(color: Neon.magenta.withValues(alpha: .7), blurRadius: 10)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
