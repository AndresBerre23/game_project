import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart'; // 🔥 Importamos el fondo animado

class ContadorTiempo extends StatefulWidget {
  const ContadorTiempo({
    super.key,
    required this.juegoIniciado,
    required this.pausado,
  });

  final bool juegoIniciado;
  final bool pausado;

  @override
  _ContadorTiempoState createState() => _ContadorTiempoState();
}

class _ContadorTiempoState extends State<ContadorTiempo> with SingleTickerProviderStateMixin {
  int _segundos = 0;
  Timer? _timer;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    if (widget.juegoIniciado && !widget.pausado) _arrancar();

    _controller = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant ContadorTiempo old) {
    super.didUpdateWidget(old);
    if (widget.juegoIniciado && !old.juegoIniciado) {
      _segundos = 0;
      _arrancar();
    }
    if (widget.pausado && !old.pausado) {
      _timer?.cancel();
    }
  }

  void _arrancar() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!widget.pausado) {
        setState(() => _segundos++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String _fmt() {
    final m = _segundos ~/ 60;
    final s = (_segundos % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final startColor = Theme.of(context).primaryColor;
    final endColor = Theme.of(context).colorScheme.secondary;

    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 20),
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
                  borderRadius: BorderRadius.circular(12), // Recorta el fondo dentro del borde
                  child: Stack(
                    children: [
                      const Positioned.fill(child: GradienteAnimado()), // 🔥 Fondo animado dentro del contador
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: NeonText(
                          text: widget.juegoIniciado ? _fmt() : '00:00',
                          fontSize: 24, // Tamaño del texto
                          textColor: Colors.white, // Color del texto
                          glowColor: const Color.fromARGB(255, 30, 255, 0), // Efecto neón verde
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