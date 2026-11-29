import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_project/data/catalogo.dart';
import 'package:game_project/data/progreso.dart';
import 'package:game_project/game/entidades.dart';
import 'package:game_project/game/nitron_game.dart';
import 'package:game_project/game/pista.dart';
import 'package:game_project/game/sprites_info.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NitronGame juego;

  setUp(() {
    final recorder = PictureRecorder();
    Canvas(recorder).drawColor(const Color(0xFFFFFFFF), BlendMode.src);
    final picture = recorder.endRecording();
    final imagen = picture.toImageSync(1, 1);
    picture.dispose();
    addTearDown(imagen.dispose);

    juego =
        NitronGame(
            coche: catalogoCoches.first,
            estilo: Estilo(underglow: 0),
            modo: ModoJuego.contrarreloj,
            control: TipoControl.tactil,
            sensibilidad: 1,
            onFin: (_) {},
            semilla: 1,
          )
          ..onGameResize(Vector2(360, 804))
          ..imgJugador = imagen
          ..infoJugador = const SpriteInfo()
          ..estado = EstadoJuego.corriendo
          ..siguienteCheckpoint = 4000;
  });

  List<Invocation> dibujarPista(double metros) {
    juego
      ..metros = metros
      ..posicion = metros * 100;
    final base = (juego.posicion / Mundo.seg).floor();
    juego.pista.asegurar(base);

    // La recta deja visibles todos los tramos que están delante de la cámara.
    for (var i = base; i < base + Mundo.dibujo; i++) {
      juego.pista.at(i)
        ..y1 = 0
        ..y2 = 0
        ..curva = 0;
    }

    final canvas = TestRecordingCanvas();
    juego.dibujar(canvas);
    return canvas.invocations.map((recorded) => recorded.invocation).toList();
  }

  test('contrarreloj solo dibuja los checkpoints de tramos visibles', () {
    int contarCheckpoints(double metros) {
      return dibujarPista(metros).where((call) {
        if (call.memberName != #drawRect) return false;
        final paint = call.positionalArguments[1] as Paint;
        return paint.color.toARGB32() == 0xFF39FF88 &&
            paint.style == PaintingStyle.stroke;
      }).length;
    }

    // A los 3,2 km, el checkpoint de 5,008 km comparte el índice circular
    // con el tramo de 3,208 km. Ningún checkpoint está a la vista todavía.
    expect(contarCheckpoints(3200), 0);
    expect(contarCheckpoints(3990), 1);
  });

  test(
    'la mancha de aceite se dibuja antes del coche sin cortar el cuadro',
    () {
      juego.objetos.add(Objeto(TipoObjeto.aceite, 2000, 0));
      final llamadas = dibujarPista(0);

      final reflejo = llamadas.indexWhere(
        (call) =>
            call.memberName == #drawOval &&
            (call.positionalArguments[1] as Paint).shader != null,
      );
      final coche = llamadas.indexWhere(
        (call) => call.memberName == #drawImageRect,
      );

      expect(reflejo, greaterThanOrEqualTo(0));
      expect(coche, greaterThan(reflejo));
    },
  );
}
