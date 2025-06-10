import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContadorMonedas extends StatefulWidget {
  const ContadorMonedas({super.key});

  @override
  State<ContadorMonedas> createState() => _ContadorMonedasState();
}

class _ContadorMonedasState extends State<ContadorMonedas> with SingleTickerProviderStateMixin {
  int _monedas = 0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _cargarMonedas();
    _controller = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();
  }

  Future<void> _cargarMonedas() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _monedas = prefs.getInt('monedas') ?? 0;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startColor = Theme.of(context).primaryColor;
    final endColor = Theme.of(context).colorScheme.secondary;

    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(top: 60, right: 20),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: _NeonBorderPainter(
                  progress: _controller.value,
                  startColor: startColor,
                  endColor: endColor,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      const Positioned.fill(child: GradienteAnimado()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: NeonText(
                          text: '🪙 $_monedas',
                          fontSize: 24,
                          textColor: Colors.white,
                          glowColor: const Color.fromARGB(255, 255, 215, 0),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NeonBorderPainter extends CustomPainter {
  final double progress;
  final Color startColor;
  final Color endColor;

  _NeonBorderPainter({
    required this.progress,
    required this.startColor,
    required this.endColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        colors: [startColor, endColor, startColor],
        stops: [
          (progress + 0.0) % 1.0,
          (progress + 0.5) % 1.0,
          (progress + 1.0) % 1.0,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final RRect rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
      Radius.circular(12),
    );

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(_NeonBorderPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
