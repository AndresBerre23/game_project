import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/material.dart';

class EscenaJuego extends StatefulWidget {
  final String fondoActual;

  const EscenaJuego({Key? key, this.fondoActual = 'paisaje.svg'}) : super(key: key);

  @override
  _EscenaJuegoState createState() => _EscenaJuegoState();
}

class _EscenaJuegoState extends State<EscenaJuego> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(seconds: 3), // Duración de la animación
      vsync: this,
    )..repeat(reverse: true); // Animación va y viene (vaivén)
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dimensiones de la pantalla
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    
    // Tween para el zoom progresivo: cambia entre 1.0 y 1.5
    final animacionZoom = Tween<double>(
      begin: 1.0,
      end: 1.5,
    ).animate(_controller);
    
    // Si deseas agregar desplazamiento vertical modifica este tween.
    // Por ahora se deja sin movimiento para asegurar que la calle esté visible.
    final animacionPosicion = Tween<double>(
      begin: 0,
      end: 0,
    ).animate(_controller);
    
    return Stack(
      children: [
        // Fondo: imagen del paisaje (estática)
        Positioned.fill(
          child: SvgPicture.asset(
            'assets/images/${widget.fondoActual}',
            fit: BoxFit.cover,
          ),
        ),
        // Carretera: animada y posicionada en la parte inferior
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Positioned(
              left: 0,
              right: 0,
              bottom: animacionPosicion.value, // Actualmente sin desplazamiento vertical
              child: Transform.scale(
                scale: animacionZoom.value, // Aplica zoom progresivo
                alignment: Alignment.bottomCenter, // Fija la parte inferior de la imagen
                child: SizedBox(
                  height: screenHeight, // Ajusta esta altura si se necesita otro recorte
                  width: screenWidth,
                  child: SvgPicture.asset(
                    'assets/images/calle.svg',
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter, // Se alinea la parte inferior de la imagen
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}