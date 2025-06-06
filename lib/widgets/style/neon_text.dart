import 'package:flutter/material.dart';

class NeonText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color textColor;
  final Color glowColor;

  const NeonText({
    super.key,
    required this.text,
    required this.fontSize,
    this.textColor = Colors.white, // Color predeterminado del texto
    this.glowColor = Colors.cyanAccent, // Color predeterminado del glow
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: textColor, // 🔥 Color del texto
        shadows: [
          Shadow(
            blurRadius: fontSize * 0.5,
            color: glowColor,
            offset: Offset(0, 0),
          ),
          Shadow(
            blurRadius: fontSize,
            color: glowColor.withOpacity(0.8),
            offset: Offset(0, 0),
          ),
        ],
      ),
    );
  }
}