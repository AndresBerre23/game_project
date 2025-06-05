import 'package:flutter/material.dart';
import 'package:game_project/widgets/escena_juego/contador_tiempo.dart';
import 'package:game_project/models/juego_modelo.dart';
import 'package:game_project/widgets/escena_juego/animacion_control.dart';
import 'package:game_project/widgets/escena_juego/carga_juego.dart';
import 'package:game_project/widgets/escena_juego/carretera_animada.dart';
import 'package:game_project/widgets/escena_juego/fondo_animado.dart';
import 'package:game_project/widgets/movimiento/margen_coche.dart'; // 🔹 Widget del coche principal

class JuegoScreen extends StatefulWidget {
  const JuegoScreen({super.key});

  @override
  _JuegoScreenState createState() => _JuegoScreenState();
}

class _JuegoScreenState extends State<JuegoScreen> {
  final MiJuego miJuego = MiJuego();
  final AnimacionControl animacionControl;
  bool imagenesCargadas = false;

  _JuegoScreenState() : animacionControl = AnimacionControl(MiJuego());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheImages();
  }

  void _precacheImages() async {
    await precacheImage(AssetImage(miJuego.fondoActual), context);
    await precacheImage(AssetImage(miJuego.carreteraActual), context);
    
    if (mounted) { // 🔹 Verifica si el widget aún está en el árbol
      setState(() {
        imagenesCargadas = true;
      });
    }

    // 🔹 Mueve el coche principal cada 15ms
    animacionControl.startAnimation(() {
      if (mounted) { // 🔹 Verificación antes de setState
        setState(() {
          miJuego.animationValue += miJuego.velocidadMovimiento * 0.016;
          if (miJuego.animationValue > MediaQuery.of(context).size.height) {
            miJuego.animationValue -= MediaQuery.of(context).size.height;
          }
        });
      }
    });

    // 🔹 Incrementa la velocidad cada 1s
    animacionControl.startIncrementoVelocidad(() {
      if (mounted) { // 🔹 Verificación antes de setState
        setState(() {
          miJuego.velocidadMovimiento += miJuego.factorIncrementoVelocidad;
        });
      }
    });

    // 🔹 Genera coches de tráfico periódicamente
    animacionControl.startTrafficAnimation(() {
      if (mounted) { // 🔹 Verificación antes de setState
        setState(() {
          miJuego.generarCocheTrafico();
          miJuego.actualizarMovimientoCoches();
        });
      }
    });
  }

  @override
  void dispose() {
    animacionControl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double anchoPantalla = MediaQuery.of(context).size.width;
    final double alturaPantalla = MediaQuery.of(context).size.height;

    return Scaffold(
      body: !imagenesCargadas
          ? const CargaJuego()
          : Stack(
              children: [
                FondoAnimado(miJuego: miJuego, anchoPantalla: anchoPantalla, alturaPantalla: alturaPantalla),
                CarreteraAnimada(miJuego: miJuego, anchoPantalla: anchoPantalla, alturaPantalla: alturaPantalla),
                const ContadorTiempo(),
                
                // 🔹 Coche principal y coches de tráfico
                const Positioned(
                  bottom: 70,
                  left: 65,
                  child: MargenCoche(),
                ),
              ],
            ),
    );
  }
}