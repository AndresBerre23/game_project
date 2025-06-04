import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class EscenaJuego extends StatefulWidget {
  final String fondoActual;

  const EscenaJuego({super.key, this.fondoActual = 'paisaje.svg'});

  @override
  _EscenaJuegoState createState() => _EscenaJuegoState();
}

class _EscenaJuegoState extends State<EscenaJuego> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animacion;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(seconds: 5), // Velocidad de desplazamiento
      vsync: this,
    )..repeat(); // Movimiento infinito

    double anchoPantalla = MediaQueryData.fromView(WidgetsBinding.instance.window).size.width;

    _animacion = Tween<double>(
      begin: 0, // Comienza desde la posición normal
      end: -anchoPantalla, // Se mueve hacia la izquierda continuamente
    ).animate(_controller);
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

    return Stack(
      children: [
        // 🔹 Paisaje en movimiento horizontal ajustado al ancho de la pantalla
        AnimatedBuilder(
          animation: _animacion,
          builder: (context, child) {
            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: _animacion.value, // Movimiento horizontal
                  child: SizedBox(
                    height: alturaPantalla,
                    width: anchoPantalla, // Ajuste automático al ancho de pantalla
                    child: SvgPicture.asset(
                      'assets/images/${widget.fondoActual}',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: _animacion.value + anchoPantalla, // Segunda imagen para efecto continuo
                  child: SizedBox(
                    height: alturaPantalla,
                    width: anchoPantalla,
                    child: SvgPicture.asset(
                      'assets/images/${widget.fondoActual}',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        // 🔹 Carretera sobre el paisaje, sin cambios
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SizedBox(
            height: alturaPantalla * 0.5, // Ajustamos la altura de la carretera
            width: anchoPantalla,
            child: SvgPicture.asset(
              'assets/images/calle.svg',
              fit: BoxFit.fitWidth, // Ajuste sin zoom
            ),
          ),
        ),
      ],
    );
  }
}