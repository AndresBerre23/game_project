import 'dart:math';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_project/data/catalogo.dart';
import 'package:game_project/data/gira_neon.dart';
import 'package:game_project/data/progreso.dart';
import 'package:game_project/game/entidades.dart';
import 'package:game_project/game/nitron_game.dart';
import 'package:game_project/game/pista.dart';
import 'package:game_project/game/sprites_info.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  NitronGame crearCarrera(GiraEtapa etapa, void Function() alTerminar) {
    final progreso = Progreso.i;
    final volumen = progreso.volEfectos;
    final vibracion = progreso.vibracion;
    progreso
      ..volEfectos = 0
      ..vibracion = false;
    addTearDown(() {
      progreso
        ..volEfectos = volumen
        ..vibracion = vibracion;
    });

    final recorder = PictureRecorder();
    Canvas(recorder).drawColor(const Color(0xFFFFFFFF), BlendMode.src);
    final picture = recorder.endRecording();
    final imagen = picture.toImageSync(1, 1);
    picture.dispose();
    addTearDown(imagen.dispose);

    final juego =
        NitronGame(
            coche: catalogoCoches.first,
            estilo: Estilo(underglow: 0),
            modo: ModoJuego.infinito,
            etapa: etapa,
            control: TipoControl.tactil,
            sensibilidad: 1,
            onFin: (_) => alTerminar(),
          )
          ..onGameResize(Vector2(360, 804))
          ..imgJugador = imagen
          ..infoJugador = const SpriteInfo()
          ..estado = EstadoJuego.corriendo
          ..vel = Mundo.desdeKmh(120);
    juego.imgTrafico.add(imagen);
    return juego;
  }

  void cercaDeMeta(NitronGame juego, GiraEtapa etapa) {
    juego
      ..posicion = etapa.distancia * 100.0 - 25
      ..metros = etapa.distancia - .25;
    juego.pista.asegurar((juego.posicion / Mundo.seg).floor());
  }

  test('Ciudad termina exactamente en meta y emite el resultado una vez', () {
    const etapa = GiraEtapa.ciudad;
    var entregas = 0;
    final juego = crearCarrera(etapa, () => entregas++);
    cercaDeMeta(juego, etapa);
    juego
      ..mejorCombo = 4
      ..monedas = 10
      ..activarNitro();

    juego.update(.05);
    juego.update(.05);

    expect(entregas, 1);
    expect(juego.estado, EstadoJuego.fin);
    expect(juego.metros, etapa.distancia.toDouble());
    expect(juego.puertas, [etapa.distancia * 100 + Mundo.jugadorZ]);
    expect(juego.resultadoGira?.meta, isTrue);
    expect(juego.resultadoGira?.objetivo1, isTrue);
    expect(juego.resultadoGira?.objetivo2, isTrue);
    expect(juego.resultadoGira?.tiempoMs, inInclusiveRange(1, 49));
  });

  test('Tocar un cono impide la estrella limpia sin terminar la carrera', () {
    const etapa = GiraEtapa.tunel;
    final juego = crearCarrera(etapa, () {});
    juego.objetos.add(Objeto(TipoObjeto.cono, juego.zJugador + 125, 0));
    juego.update(.05);
    expect(juego.estado, EstadoJuego.corriendo);
    expect(juego.esTunel(juego.zJugador), isTrue);

    cercaDeMeta(juego, etapa);
    juego.update(.05);
    expect(juego.resultadoGira?.meta, isTrue);
    expect(juego.resultadoGira?.objetivo1, isFalse);
    expect(juego.resultadoGira?.objetivo2, isTrue);
  });

  test('Las rutas tienen geometría propia y una recta final repetible', () {
    final curvasIniciales = <double>{};
    for (final etapa in GiraEtapa.values) {
      final pista = Pista(Random(1), etapa: etapa);
      final otra = Pista(Random(99), etapa: etapa)..dificultad = 12000;
      curvasIniciales.add(pista.at(60).curva);
      expect(pista.at(60).curva, otra.at(60).curva);
      expect(pista.at(60).y2, otra.at(60).y2);

      final meta = (etapa.distancia * 100 / Mundo.seg).floor();
      pista.asegurar(meta - 80);
      otra.asegurar(meta - 160);
      otra.asegurar(meta - 80);
      expect(pista.at(meta).indice, meta);
      expect(pista.at(meta).curva, 0);
      expect(pista.at(meta).y2, otra.at(meta).y2);
    }
    expect(curvasIniciales.length, GiraEtapa.values.length);
  });
}
