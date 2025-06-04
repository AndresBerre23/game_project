import 'package:flutter/material.dart';
import 'dart:async';
import '../widgets/escena_juego.dart';
import '../widgets/personaje_widget.dart';

class GameWidget extends StatefulWidget {
  const GameWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _GameWidgetState createState() => _GameWidgetState();
}

class _GameWidgetState extends State<GameWidget> {
  int segundos = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => segundos++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const EscenaJuego(),

        const Align(
          alignment: Alignment(0, 0.5),
          child: PersonajeWidget(),
        ),

        Positioned(
          top: 16,
          left: 16,
          child: Text(
            'Tiempo: $segundos s',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}