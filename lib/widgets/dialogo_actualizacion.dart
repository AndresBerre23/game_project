import 'package:flutter/material.dart';
import 'package:game_project/widgets/style/componentes_neon.dart';
import 'package:game_project/widgets/style/neon_text.dart'; // 🔥 Importando estilos neón
import 'package:url_launcher/url_launcher.dart';

class DialogoActualizacion {
  static void mostrar(BuildContext context, String mensaje, String url) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8), // 🔥 Fondo oscuro con opacidad
      barrierDismissible: false, // 🚫 Evita cerrar tocando fuera
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // 🚫 Evita cerrar con botón atrás
          child: AlertDialog(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: Color.fromARGB(255, 139, 24, 255), width: 4), // 🔥 Borde neón animado
            ),
            title: NeonText(
              text: "⚠️ ¡Actualización requerida!",
              fontSize: 24,
              textColor: Colors.white,
              glowColor: Colors.redAccent, // ✨ Brillo rojo intenso
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeonText(
                  text: mensaje,
                  fontSize: 20,
                  textColor: Colors.white,
                  glowColor: Colors.cyanAccent, // 🌟 Resaltado en azul neón
                ),
                const SizedBox(height: 15),
                _AnimatedUpdateIcon(colorNeon: Colors.redAccent), // 🔥 Ícono animado
              ],
            ),
            actions: [
              Center(
                child: NeonButtonBorder(
                  text: "Actualizar ahora",
                  fontSize: 20,
                  startColor: Colors.greenAccent, // 🎯 Color inicial del borde neón
                  endColor: Colors.blueAccent, // ⚡ Transición del color neón
                  onPressed: () => launchUrl(Uri.parse(url)), // 🚀 Redirige al APK en GitHub
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// 🔥 Ícono de actualización animado con efecto neón
class _AnimatedUpdateIcon extends StatefulWidget {
  final Color colorNeon;
  const _AnimatedUpdateIcon({required this.colorNeon});

  @override
  _AnimatedUpdateIconState createState() => _AnimatedUpdateIconState();
}

class _AnimatedUpdateIconState extends State<_AnimatedUpdateIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: -0.2,
      upperBound: 0.2,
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
        return Transform.scale(
          scale: 1 + _controller.value,
          child: Icon(
            Icons.system_update_alt_rounded,
            size: 50,
            color: widget.colorNeon,
          ),
        );
      },
    );
  }
}