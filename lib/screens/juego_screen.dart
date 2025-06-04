import 'package:flutter/material.dart';
import 'package:game_project/widgets/widget_juego.dart';

class JuegoScreen extends StatelessWidget {
  const JuegoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GameWidget(),
      ),
    );
  }
}