import 'package:flutter/material.dart';
import 'package:game_project/widgets/widget_juego.dart';

class JuegoScreen extends StatelessWidget {
  const JuegoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: WidgetJuego(), // 🔹 Ahora `JuegoScreen` contiene `WidgetJuego`
    );
  }
}