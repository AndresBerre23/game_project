// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:game_project/main.dart';

// void main() {
//   testWidgets('El juego carga correctamente', (WidgetTester tester) async {
//     // Construimos el widget del juego y lo envolvemos en MaterialApp.
//     await tester.pumpWidget(
//       MaterialApp(
//         home: MyApp(),
//       ),
//     );

//     // Verificamos que, al iniciar, se muestra la pantalla de carga (Splash).
//     // Se asume que el Splash se identifica con la Key 'splash'.
//     expect(find.byKey(const Key('splash')), findsOneWidget);

//     // Simulamos pasar 4 segundos, por ejemplo, el tiempo de duración del splash.
//     await tester.pump(const Duration(seconds: 4));
//     await tester.pumpAndSettle();

//     // Verificamos que el splash desapareció (ya no se encuentra la key 'splash')
//     expect(find.byKey(const Key('splash')), findsNothing);

//     // Y verificamos que el widget principal del juego (MiJuego) sigue presente.
//     expect(find.byType(MiJuego), findsOneWidget);
//   });
// }