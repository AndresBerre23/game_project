import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:game_project/game/game_controller.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  final miJuego = MiJuego();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: GameWidget(
          game: miJuego,
          overlayBuilderMap: {
            'background': (BuildContext context, MiJuego game) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: SvgPicture.asset(
                      'assets/images/paisaje.svg',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 200,
                    child: SvgPicture.asset(
                      'assets/images/calle.svg',
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ],
              );
            },
          },
          initialActiveOverlays: const ['background'],
        ),
      ),
    ),
  );
}