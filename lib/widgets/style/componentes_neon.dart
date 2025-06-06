import 'package:flutter/material.dart';
import 'dart:math';

/// 🔹 BOTÓN CON FONDO DEGRADADO SUAVE Y ANIMADO
class NeonButtonFull extends StatefulWidget {
  final String text;
  final double fontSize;
  final Color startColor;
  final Color endColor;
  final VoidCallback onPressed;

  const NeonButtonFull({
    super.key,
    required this.text,
    required this.fontSize,
    required this.startColor,
    required this.endColor,
    required this.onPressed,
  });

  @override
  _NeonButtonFullState createState() => _NeonButtonFullState();
}

class _NeonButtonFullState extends State<NeonButtonFull>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> gradientColors = [
      widget.startColor,
      Color.lerp(widget.startColor, widget.endColor, 0.25)!,
      widget.endColor,
      Color.lerp(widget.endColor, widget.startColor, 0.25)!,
      widget.startColor,
    ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: SweepGradient(
              colors: gradientColors,
              transform: GradientRotation(2 * pi * _controller.value),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: widget.fontSize * 2,
                vertical: widget.fontSize * 0.8,
              ),
              backgroundColor: Colors.transparent,
              shadowColor: widget.endColor.withOpacity(0.6),
              elevation: 16,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: widget.onPressed,
            child: Text(
              widget.text,
              style: TextStyle(
                fontSize: widget.fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 🔸 BOTÓN CON BORDE DEGRADADO SUAVE Y ANIMADO
class NeonButtonBorder extends StatefulWidget {
  final String text;
  final double fontSize;
  final Color startColor;
  final Color endColor;
  final VoidCallback onPressed;

  const NeonButtonBorder({
    super.key,
    required this.text,
    required this.fontSize,
    required this.startColor,
    required this.endColor,
    required this.onPressed,
  });

  @override
  _NeonButtonBorderState createState() => _NeonButtonBorderState();
}

class _NeonButtonBorderState extends State<NeonButtonBorder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _NeonBorderPainter(
            progress: _controller.value,
            startColor: widget.startColor,
            endColor: widget.endColor,
          ),
          child: Container(
            padding: const EdgeInsets.all(4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.fontSize * 2,
                    vertical: widget.fontSize * 0.8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  side: BorderSide.none,
                  backgroundColor: Colors.black,
                ),
                onPressed: widget.onPressed,
                child: Text(
                  widget.text,
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
    final colors = [
      startColor,
      Color.lerp(startColor, endColor, 0.25)!,
      endColor,
      Color.lerp(endColor, startColor, 0.25)!,
      startColor,
    ];

    final paint = Paint()
      ..shader = SweepGradient(
        colors: colors,
        transform: GradientRotation(2 * pi * progress),
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final RRect rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      const Radius.circular(12),
    );

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
