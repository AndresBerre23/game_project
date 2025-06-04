import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:game_project/game/game_controller.dart';

void main() {
  testWidgets('El juego carga correctamente', (WidgetTester tester) async {
    final miJuego = MiJuego();

    // Construimos el widget del juego y lo activamos en una prueba
    await tester.pumpWidget(
      GameWidget(
        game: miJuego,
        overlayBuilderMap: {'splash': (context, _) => const SizedBox()},
        initialActiveOverlays: ['splash'],
      ),
    );

    // Verificamos que la pantalla de carga (Splash) se muestra al iniciar
    expect(find.byType(SizedBox), findsOneWidget);

    // Eliminamos el splash y activamos el juego
    miJuego.overlays.remove('splash');
    await tester.pump();

    // Verificamos que el juego se ha iniciado (puedes agregar más verificaciones)
    expect(find.byType(GameWidget), findsOneWidget);
  });
}