import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_project/data/gira_neon.dart';
import 'package:game_project/data/progreso.dart';
import 'package:shared_preferences/shared_preferences.dart';

ResultadoGira llegada(
  GiraEtapa etapa, {
  bool meta = true,
  bool objetivo1 = false,
  bool objetivo2 = false,
}) => ResultadoGira(
  etapa: etapa,
  meta: meta,
  objetivo1: objetivo1,
  objetivo2: objetivo2,
  tiempoMs: 55000,
);

void main() {
  final p = Progreso.i;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'progreso': jsonEncode({
        'monedas': 35,
        'records': {'infinito': 2100},
      }),
    });
    await p.cargar();
  });

  test('la meta abre la etapa siguiente y los intentos suman estrellas', () {
    expect(p.etapaDesbloqueada(GiraEtapa.ciudad), isTrue);
    expect(p.etapaDesbloqueada(GiraEtapa.tunel), isFalse);
    expect(p.estrellasGira, 0);

    p.registrarGira(llegada(GiraEtapa.tunel), monedasGanadas: 5);
    p.registrarGira(
      llegada(GiraEtapa.ciudad, meta: false, objetivo1: true),
      monedasGanadas: 5,
    );
    expect(p.estrellasGira, 0);
    expect(p.monedas, 35);

    p.registrarGira(
      llegada(GiraEtapa.ciudad, objetivo1: true),
      monedasGanadas: 5,
    );
    expect(p.etapaDesbloqueada(GiraEtapa.tunel), isTrue);
    expect(p.estrellasEtapa(GiraEtapa.ciudad), 2);

    p.registrarGira(
      llegada(GiraEtapa.ciudad, objetivo2: true),
      monedasGanadas: -3,
    );
    p.registrarGira(llegada(GiraEtapa.ciudad), monedasGanadas: 2);
    expect(p.estrellasGira, 3);
    expect(p.objetivoGiraLogrado(GiraEtapa.ciudad, 1), isTrue);
    expect(p.objetivoGiraLogrado(GiraEtapa.ciudad, 2), isTrue);
    expect(p.monedas, 42);
    expect(p.record(ModoJuego.infinito), 2100);
    expect(p.partidas, 0);
    expect(p.xp, 0);
  });

  test('la estela se desbloquea una vez y se mantiene al cargar', () async {
    expect(
      p.registrarGira(llegada(GiraEtapa.ciudad, objetivo1: true)),
      isFalse,
    );
    expect(p.registrarGira(llegada(GiraEtapa.tunel)), isFalse);
    expect(p.etapaDesbloqueada(GiraEtapa.atardecer), isTrue);
    expect(p.registrarGira(llegada(GiraEtapa.atardecer)), isTrue);
    expect(p.registrarGira(llegada(GiraEtapa.atardecer)), isFalse);
    await p.guardar();

    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString('progreso')!;
    SharedPreferences.setMockInitialValues({'progreso': guardado});
    await p.cargar();

    expect(p.giraCompletada, isTrue);
    expect(p.estrellasGira, 4);
    expect(p.objetivoGiraLogrado(GiraEtapa.ciudad, 1), isTrue);
    expect(p.objetivoGiraLogrado(GiraEtapa.ciudad, 2), isFalse);
    expect(p.estiloDe(p.seleccionado).estela, isNot(estelaGiraNeon));
    expect(p.registrarGira(llegada(GiraEtapa.atardecer)), isFalse);
  });
}
