import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:game_project/models/juego_modelo.dart';
import 'package:game_project/widgets/escena_juego/animacion_control.dart';
import 'package:game_project/widgets/escena_juego/carga_juego.dart';
import 'package:game_project/widgets/escena_juego/carretera_animada.dart';
import 'package:game_project/widgets/escena_juego/contador_tiempo.dart';
import 'package:game_project/widgets/escena_juego/dialogo_inicio_juego.dart';
import 'package:game_project/widgets/escena_juego/fondo_animado.dart';
import 'package:game_project/widgets/movimiento/margen_coche.dart';

class Constantes {
  static late double anchoPantalla;
  static late double alturaPantalla;

  static void inicializar(BuildContext context) {
    final size = MediaQuery.of(context).size;
    anchoPantalla = size.width;
    alturaPantalla = size.height;
  }
}

class JuegoScreen extends StatefulWidget {
  final String cocheSeleccionado; // 🔹 Recibe el coche elegido

  const JuegoScreen({super.key, required this.cocheSeleccionado});

  @override
  JuegoScreenState createState() => JuegoScreenState();
}

class JuegoScreenState extends State<JuegoScreen> {
  final MiJuego miJuego;
  late final AnimacionControl animControl;

  bool imagenesOk = false;
  bool juegoIniciado = false;
  bool juegoDetenido = false;
  // ignore: prefer_typing_uninitialized_variables
  var corriendoPlayer;
  // ignore: prefer_typing_uninitialized_variables
  var fondoCarreraPlayer;

  JuegoScreenState() : miJuego = MiJuego() {
     FlameAudio.bgm.play('corriendo.mp3');

    animControl = AnimacionControl(miJuego);
  }

  void detenerJuego() {
    if (!mounted) return;
    FlameAudio.bgm.stop();
    FlameAudio.play('choque.mp3');
    setState(() => juegoDetenido = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Constantes.inicializar(context);
    _precache();
  }

  void _precache() async {
    await precacheImage(AssetImage(miJuego.fondoActual), context);
    await precacheImage(AssetImage(miJuego.carreteraActual), context);
    await precacheImage(
      AssetImage(widget.cocheSeleccionado),
      context,
    ); // 🔹 Precarga la imagen del coche

    if (!mounted) return;
    setState(() => imagenesOk = true);

    animControl.startAnimation(() {
      if (!mounted || juegoDetenido) return;
      setState(() {
        miJuego.animationValue += miJuego.velocidadMovimiento * 0.016;
        if (miJuego.animationValue > Constantes.alturaPantalla) {
          miJuego.animationValue -= Constantes.alturaPantalla;
        }
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      DialogoInicioGiro.mostrar(context, _arrancarJuego);
    });
  }

  void _arrancarJuego() {
    if (!mounted) return;
    setState(() => juegoIniciado = true);

    animControl.startIncrementoVelocidad(() {
      if (!mounted || juegoDetenido) return;
      setState(
        () => miJuego.velocidadMovimiento += miJuego.factorIncrementoVelocidad,
      );
    });

    animControl.startTrafficAnimation(() {
      if (!mounted || juegoDetenido) return;
      setState(() {
        miJuego.generarCocheTrafico();
        miJuego.actualizarMovimientoCoches();
      });
    });
  }

  @override
  void dispose() {
    animControl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          !imagenesOk
              ? const CargaJuego()
              : Stack(
                children: [
                  FondoAnimado(
                    miJuego: miJuego,
                    anchoPantalla: Constantes.anchoPantalla,
                    alturaPantalla: Constantes.alturaPantalla,
                  ),
                  CarreteraAnimada(
                    miJuego: miJuego,
                    anchoPantalla: Constantes.anchoPantalla,
                    alturaPantalla: Constantes.alturaPantalla,
                  ),
                  ContadorTiempo(
                    juegoIniciado: juegoIniciado,
                    pausado: juegoDetenido,
                  ),
                  if (juegoIniciado && !juegoDetenido)
                    Positioned(
                      bottom: Constantes.alturaPantalla * 0.10,
                      child: MargenCoche(
                        cocheSeleccionado: widget.cocheSeleccionado,
                      ), // 🔹 Usa el coche elegido
                    ),
                ],
              ),
    );
  }
}
