import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:game_project/widgets/style/componentes_neon.dart';
import 'package:game_project/widgets/style/neon_text.dart';
import 'package:game_project/widgets/style/gradiente_animado.dart'; 
class DialogoInicioGiro {
  static void mostrar(BuildContext context, VoidCallback onClose) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double fontSize = screenWidth * 0.04;  

    showDialog(
      context: context,
      barrierColor: const Color.fromARGB(132, 0, 0, 0).withOpacity(0.8),
      barrierDismissible: false,  
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, 
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(
                color: Color.fromARGB(255, 139, 24, 255),
                width: 4,
              ),  
            ),
            contentPadding: EdgeInsets.zero,  
            content: ClipRRect(
              borderRadius: BorderRadius.circular(15), 
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: GradienteAnimado(),
                  ),  
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NeonText(
                          text: "¡Bienvenido!",
                          fontSize: fontSize * 1.4,
                          textColor: Colors.white,
                          glowColor: Colors.cyanAccent,
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: [
                            Text(
                              "Dirige el coche inclinando tu teléfono.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fontSize,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),
                        _AnimatedPhoneIcon(
                          colorNeon: Colors.cyanAccent,
                        ), 

                        const SizedBox(height: 10),
                        Column(
                          children: [
                            Text(
                              "Llega lo más lejos posible y gana",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fontSize,
                              ),
                            ),
                          ],
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "100",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fontSize*1.2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Image.asset(
                              "assets/images/coin.png",
                              width: fontSize*1.2,  
                              height: fontSize*1.2,
                            ),
                            Text(
                              "/min",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fontSize*1.2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Center(
                          child: NeonButtonBorder(
                            text: "¡Empezar!",
                            fontSize: fontSize * 1.5,
                            startColor: const Color.fromARGB(
                              255,
                              0,
                              208,
                              0,
                            ),  
                            endColor: const Color.fromARGB(
                              255,
                              155,
                              152,
                              1,
                            ),  
                            onPressed: () {
                              FlameAudio.play('selected.mp3');
                              Navigator.pop(context);
                              onClose();  
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

 
class _AnimatedPhoneIcon extends StatefulWidget {
  final Color colorNeon;
  const _AnimatedPhoneIcon({required this.colorNeon});

  @override
  _AnimatedPhoneIconState createState() => _AnimatedPhoneIconState();
}

class _AnimatedPhoneIconState extends State<_AnimatedPhoneIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: -0.3,
      upperBound: 0.3,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value,
          child: Icon(Icons.phone_android, size: 50, color: widget.colorNeon),
        );
      },
    );
  }
}