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

    double alturaPantalla = MediaQueryData.fromView(WidgetsBinding.instance.window).size.height;

    _animacion = Tween<double>(
      begin: 0, // Inicio en la pantalla
      end: -alturaPantalla, // Se mueve hacia abajo
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double alturaPantalla = MediaQuery.of(context).size.height;
    final double anchoPantalla = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        // 🔹 Fondo en movimiento infinito (2 imágenes para efecto continuo)
        AnimatedBuilder(
          animation: _animacion,
          builder: (context, child) {
            return Stack(
              children: [
                Positioned(
                  top: _animacion.value, // Primer fondo moviéndose hacia abajo
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: alturaPantalla,
                    width: anchoPantalla,
                    child: SvgPicture.asset(
                      'assets/images/${widget.fondoActual}',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: _animacion.value + alturaPantalla, // Segundo fondo para continuidad
                  left: 0,
                  right: 0,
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
        // 🔹 Carretera sobre el paisaje, moviéndose sincronizadamente
        AnimatedBuilder(
          animation: _animacion,
          builder: (context, child) {
            return Stack(
              children: [
                Positioned(
                  top: _animacion.value, // Primera carretera moviéndose junto con el fondo
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: alturaPantalla,
                    width: anchoPantalla,
                    child: SvgPicture.asset(
                      'assets/images/calle.svg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: _animacion.value + alturaPantalla, // Segunda carretera para efecto continuo
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: alturaPantalla,
                    width: anchoPantalla,
                    child: SvgPicture.asset(
                      'assets/images/calle.svg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}