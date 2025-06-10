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
      duration: const Duration(seconds: 2), // Más rápido para cambio más visible
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -3.5, end: 3.5).animate( // Mayor amplitud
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
              colors: [
                Colors.deepPurple,
                const Color.fromARGB(255, 77, 0, 220),
                Colors.indigo,
                const Color.fromARGB(255, 3, 158, 219),
                Colors.deepPurple,
              ], // Más colores y contraste
              stops: [0.0, 0.25, 0.5, 0.75, 1.0], // Distribución más uniforme
              begin: Alignment(_animation.value, -1.0),
              end: Alignment(-_animation.value, 1.0),
            ),
          ),
        );
      },
    );
  }
}
