import 'package:flutter/material.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart'; // Importamos el fondo animado

/// 🔹 BOTÓN CON FONDO Y BORDE DEGRADADO SUAVE Y ANIMADO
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

class _NeonButtonFullState extends State<NeonButtonFull> with SingleTickerProviderStateMixin {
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
    return IntrinsicWidth( // Ajusta el ancho al contenido
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            width: 4,
            color: widget.startColor, // Borde con color del degradado
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12), // Recortamos para que el gradiente se quede dentro
          child: Stack(
            children: [
              Positioned.fill(child: GradienteAnimado()), // Ahora el fondo animado está **dentro** del botón
              Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) {
                    return ElevatedButton(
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
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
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

class _NeonButtonBorderState extends State<NeonButtonBorder> with SingleTickerProviderStateMixin {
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
    return IntrinsicWidth( // Ajusta el ancho al contenido
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            width: 4,
            color: widget.startColor, // Borde con color del degradado
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10), // Recortamos para que el gradiente se quede dentro
          child: Stack(
            children: [
              Positioned.fill(child: GradienteAnimado()), // Ahora el fondo animado está **dentro** del botón
              Center(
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
                    backgroundColor: Colors.transparent,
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
            ],
          ),
        ),
      ),
    );
  }
}