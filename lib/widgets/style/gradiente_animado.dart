import 'package:flutter/material.dart';

class GradienteAnimado extends StatefulWidget {
  const GradienteAnimado({super.key});

  @override
  _GradienteAnimadoState createState() => _GradienteAnimadoState();
}

class _GradienteAnimadoState extends State<GradienteAnimado>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), // Animación rápida
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -2.5, end: 2.5).animate( // Mayor amplitud de movimiento
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.indigo, Colors.deepPurple], // Más énfasis en púrpura
              stops: [0.3, 0.7, 1.0], // Define cómo se mezclan los colores
              begin: Alignment(_animation.value, -1.0),
              end: Alignment(-_animation.value, 1.0),
            ),
          ),
        );
      },
    );
  }
}