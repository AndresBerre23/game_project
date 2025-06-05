import 'package:flutter/material.dart';

class DialogoInicioGiro {
  static void mostrar(BuildContext context, VoidCallback onClose) {
    final Color colorPrimario = Theme.of(context).primaryColor; // Color neón desde el tema

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8), // Fondo más oscuro
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black, // Fondo negro total
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: colorPrimario, width: 2), // Borde neón
          ),
          title: Text(
            "¡Bienvenido!",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Dirige el coche inclinando tu teléfono.\nEvita los obstáculos y llega lo más lejos posible.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 15),
              _AnimatedPhoneIcon(colorNeon: colorPrimario), // Ícono animado con color neón
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black, // Fondo negro
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: colorPrimario, width: 2), // Borde neón
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  onClose(); // Llamamos a la función para iniciar el juego
                },
                child: Text(
                  "¡Empezar!",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Ícono animado con color neón
class _AnimatedPhoneIcon extends StatefulWidget {
  final Color colorNeon;
  const _AnimatedPhoneIcon({required this.colorNeon}); // Recibe el color primario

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
      duration: Duration(seconds: 1),
      lowerBound: -0.3,
      upperBound: 0.3,
    )..repeat(reverse: true); // Hace que gire de lado a lado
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
          child: Icon(
            Icons.phone_android,
            size: 50,
            color: widget.colorNeon, // Color neón basado en el tema
          ),
        );
      },
    );
  }
}