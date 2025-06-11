import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:game_project/screens/splash_screen.dart';
import 'package:game_project/screens/juego_screen.dart';
import 'package:game_project/widgets/Coche/coches_skins.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/componentes_neon.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart';
import 'package:game_project/models/usuario.dart';

class MenuSeleccionScreen extends StatefulWidget {
  const MenuSeleccionScreen({super.key});

  @override
  _MenuSeleccionScreenState createState() => _MenuSeleccionScreenState();
}

class _MenuSeleccionScreenState extends State<MenuSeleccionScreen> with SingleTickerProviderStateMixin {
  int cocheSeleccionado = 0;
  Usuario? usuario;
  List<Map<String, dynamic>> cochesOrdenados = [];
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _cargarDatosUsuario();
  }

  Future<void> _cargarDatosUsuario() async {
    usuario = await Usuario.cargarDatos();
    _ordenarCoches();
    setState(() {});
  }

  void _ordenarCoches() {
    if (usuario == null) return;

    List<Map<String, dynamic>> comprados = [];
    List<Map<String, dynamic>> noComprados = [];

    for (var coche in CochesSkins.coches) {
      if (CochesSkins.cocheComprado(coche["imagen"], usuario!)) {
        comprados.add(coche);
      } else {
        noComprados.add(coche);
      }
    }

    noComprados.sort((a, b) => a["precio"].compareTo(b["precio"]));
    cochesOrdenados = [...comprados, ...noComprados];
  }

  Future<void> _comprarCoche() async {
    if (usuario == null) return;

    final cocheActual = cochesOrdenados[cocheSeleccionado];
    final imagen = cocheActual["imagen"];
    final precio = cocheActual["precio"];

    if (!usuario!.cochesComprados.contains(imagen)) {
      if (usuario!.monedas >= precio) {
        usuario!.cochesComprados.add(imagen);
        usuario!.restarMonedas(precio);
        await usuario!.guardarDatos();

        _ordenarCoches();
        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("¡Has comprado el coche! 🚗💨")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No tienes suficientes monedas 😢")),
        );
      }
    }
  }

  void _cambiarCoche(bool siguiente) {
    if (cochesOrdenados.isEmpty) return;

    setState(() {
      cocheSeleccionado = siguiente
          ? (cocheSeleccionado + 1) % cochesOrdenados.length
          : (cocheSeleccionado - 1 + cochesOrdenados.length) % cochesOrdenados.length;
      FlameAudio.play('next.mp3', volume: 0.8);
    });
  }

  void _seleccionarCoche() {
    FlameAudio.bgm.stop();
    FlameAudio.play('enciende.mp3');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JuegoScreen(cocheSeleccionado: cochesOrdenados[cocheSeleccionado]["imagen"]),
      ),
    );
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

    if (usuario == null || cochesOrdenados.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final cocheActual = cochesOrdenados[cocheSeleccionado];
    final bool comprado = usuario!.cochesComprados.contains(cocheActual["imagen"]);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.home, color: Colors.cyanAccent, size: anchoPantalla * 0.08),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => SplashScreen()),
            );
          },
        ),
        title: NeonText(
          text: "Seleccionar coche",
          fontSize: anchoPantalla * 0.07,
          textColor: Colors.white,
          glowColor: const Color.fromARGB(255, 0, 234, 255),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          const GradienteAnimado(),

          SafeArea(
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.velocity.pixelsPerSecond.dx > 0) {
                  _cambiarCoche(false);
                } else if (details.velocity.pixelsPerSecond.dx < 0) {
                  _cambiarCoche(true);
                }
              },
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: alturaPantalla * 0.015),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        NeonText(
                          text: "Dinero: ",
                          fontSize: anchoPantalla * 0.06,
                          textColor: Colors.yellowAccent,
                          glowColor: Colors.yellowAccent,
                        ),
                        Image.asset(
                          "assets/images/coin.png",
                          width: anchoPantalla * 0.05,
                          height: anchoPantalla * 0.05,
                        ),
                        NeonText(
                          text: "${usuario!.monedas}",
                          fontSize: anchoPantalla * 0.06,
                          textColor: Colors.yellowAccent,
                          glowColor: Colors.yellowAccent,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_left, size: anchoPantalla * 0.14, color: Colors.cyanAccent),
                              onPressed: () => _cambiarCoche(false),
                            ),
                            Column(
                              children: [
                                AnimatedBuilder(
                                  animation: _pulseAnimation,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _pulseAnimation.value,
                                      child: Image.asset(
                                        cocheActual["imagen"],
                                        width: anchoPantalla * 0.5,
                                        height: alturaPantalla * 0.35,
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: alturaPantalla * 0.025),
                                if (!comprado)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      NeonText(
                                        text: "Precio:",
                                        fontSize: anchoPantalla * 0.06,
                                        textColor: Colors.yellowAccent,
                                        glowColor: Colors.yellowAccent,
                                      ),
                                      Image.asset(
                                        "assets/images/coin.png",
                                        width: anchoPantalla * 0.05,
                                        height: anchoPantalla * 0.05,
                                      ),
                                      NeonText(
                                        text: "${cocheActual["precio"]}",
                                        fontSize: anchoPantalla * 0.06,
                                        textColor: Colors.yellowAccent,
                                        glowColor: Colors.yellowAccent,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            IconButton(
                              icon: Icon(Icons.arrow_right, size: anchoPantalla * 0.14, color: Colors.cyanAccent),
                              onPressed: () => _cambiarCoche(true),
                            ),
                          ],
                        ),
                        SizedBox(height: alturaPantalla * 0.05),
                        if (comprado)
                          NeonButtonFull(
                            text: "Continuar",
                            fontSize: anchoPantalla * 0.06,
                            startColor: Colors.cyanAccent,
                            endColor: Colors.blueAccent,
                            onPressed: _seleccionarCoche,
                          )
                        else if (usuario!.monedas >= cocheActual["precio"])
                          NeonButtonFull(
                            text: "Comprar",
                            fontSize: anchoPantalla * 0.06,
                            startColor: Colors.greenAccent,
                            endColor: Colors.lightGreen,
                            onPressed: _comprarCoche,
                          )
                        else
                          NeonText(
                            text: "Dinero insuficiente",
                            fontSize: anchoPantalla * 0.06,
                            textColor: Colors.redAccent,
                            glowColor: Colors.redAccent,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
