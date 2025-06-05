// lib/screens/juego_screen.dart
//
// Corregido: se importa y se llama   DialogoInicioGiro  (no DialogoInicioJuego)
// ---------------------------------------------------------------------------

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
    anchoPantalla  = size.width;
    alturaPantalla = size.height;
  }
}

class JuegoScreen extends StatefulWidget {
  const JuegoScreen({super.key});
  @override
  JuegoScreenState createState() => JuegoScreenState();
}

class JuegoScreenState extends State<JuegoScreen> {
  /* ----------------- MODELO Y CONTROL DE ANIMACIÓN ----------------- */
  final MiJuego miJuego;
  late final AnimacionControl animControl;

  /* ----------------- FLAGS DE ESTADO ----------------- */
  bool imagenesOk    = false;
  bool juegoIniciado = false;
  bool juegoDetenido = false;   // ← congela animación y cronómetro

  /* ----------------- CONSTRUCTOR ----------------- */
  JuegoScreenState() : miJuego = MiJuego() {
    animControl = AnimacionControl(miJuego);
  }

  /* ----- API pública (MargenCocheController llama para pausar) ----- */
  void detenerJuego() => setState(() => juegoDetenido = true);

  /* ----------------- CICLO DE VIDA ----------------- */
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Constantes.inicializar(context);
    _precache();
  }

  void _precache() async {
    await precacheImage(AssetImage(miJuego.fondoActual),     context);
    await precacheImage(AssetImage(miJuego.carreteraActual), context);

    if (mounted) setState(() => imagenesOk = true);

    // bucle fondo/carretera a velocidad constante
    animControl.startAnimation(() {
      if (!mounted || juegoDetenido) return;
      setState(() {
        miJuego.animationValue += miJuego.velocidadMovimiento * 0.016;
        if (miJuego.animationValue > Constantes.alturaPantalla) {
          miJuego.animationValue -= Constantes.alturaPantalla;
        }
      });
    });

    // diálogo de giro al inicio  ✅ cambio aquí
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => DialogoInicioGiro.mostrar(context, _arrancarJuego),
    );
  }

  void _arrancarJuego() {
    setState(() => juegoIniciado = true);

    // incremento de velocidad
    animControl.startIncrementoVelocidad(() {
      if (!mounted || juegoDetenido) return;
      setState(() => miJuego.velocidadMovimiento += miJuego.factorIncrementoVelocidad);
    });

    // tráfico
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

  /* ----------------- UI ----------------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: !imagenesOk
          ? const CargaJuego()
          : Stack(
              children: [
                // ➊ Fondo / carretera siempre visibles; se congelan con juegoDetenido
                FondoAnimado(
                  miJuego: miJuego,
                  anchoPantalla:  Constantes.anchoPantalla,
                  alturaPantalla: Constantes.alturaPantalla,
                ),
                CarreteraAnimada(
                  miJuego: miJuego,
                  anchoPantalla:  Constantes.anchoPantalla,
                  alturaPantalla: Constantes.alturaPantalla,
                ),

                // ➋ HUD
                ContadorTiempo(
                  juegoIniciado: juegoIniciado,
                  pausado:       juegoDetenido,   // frena el cronómetro
                ),

                // ➌ Coche solo mientras el juego está activo
                if (juegoIniciado && !juegoDetenido)
                  Positioned(
                    bottom: Constantes.alturaPantalla * 0.10,
                    child: const MargenCoche(),
                  ),
              ],
            ),
    );
  }
}