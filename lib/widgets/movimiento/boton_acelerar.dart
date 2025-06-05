import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BotonAcelerar extends StatefulWidget {
  final VoidCallback onPressStart;
  final VoidCallback onPressEnd;

  const BotonAcelerar({super.key, required this.onPressStart, required this.onPressEnd});

  @override
  _BotonAcelerarState createState() => _BotonAcelerarState();
}

class _BotonAcelerarState extends State<BotonAcelerar> {
  double _scale = 1.0;

  void _onPressStart() {
    setState(() => _scale = 0.8); // 🔹 Se hace más pequeño al presionar
    widget.onPressStart();
  }

  void _onPressEnd() {
    setState(() => _scale = 1.0); // 🔹 Vuelve a su tamaño normal al soltar
    widget.onPressEnd();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _onPressStart(), // Presiona inmediatamente
      onTapUp: (_) => _onPressEnd(), // Suelta inmediatamente
      child: Transform.scale(
        scale: _scale,
        child: SvgPicture.asset(
          'assets/images/acelerador.svg', // 🔹 Solo el ícono sin fondo
          width: 90,
          height: 90,
        ),
      ),
    );
  }
}