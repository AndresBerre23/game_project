import 'package:flutter/material.dart';
import 'package:game_project/widgets/escena_juego/contador_tiempo.dart';
import 'package:game_project/models/juego_modelo.dart';
import 'package:game_project/widgets/escena_juego/animacion_control.dart';
import 'package:game_project/widgets/escena_juego/carga_juego.dart';
import 'package:game_project/widgets/escena_juego/carretera_animada.dart';
import 'package:game_project/widgets/escena_juego/fondo_animado.dart';
import 'package:game_project/widgets/movimiento/margen_coche.dart'; // 🔹 Importamos el nuevo archivo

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
    setState(() {
      imagenesCargadas = true;
    });

    animacionControl.startAnimation(() {
      setState(() {
        miJuego.animationValue += miJuego.velocidadMovimiento * 0.016;
        if (miJuego.animationValue > MediaQuery.of(context).size.height) {
          miJuego.animationValue -= MediaQuery.of(context).size.height;
        }
      });
    });

    animacionControl.startIncrementoVelocidad(() {
      setState(() {
        miJuego.velocidadMovimiento += miJuego.factorIncrementoVelocidad;
      });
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

                // 🔹 Usamos el nuevo widget MargenCoche
                const Positioned(
                  bottom: 70, // Mantiene la ubicación original
                  left: 65,
                  child: MargenCoche(), // Reemplazamos el código anterior con este nuevo widget
                ),
              ],
            ),
    );
  }
}