import 'package:flutter_test/flutter_test.dart';
import 'package:game_project/data/catalogo.dart';
import 'package:game_project/data/misiones.dart';
import 'package:game_project/data/progreso.dart';
import 'package:shared_preferences/shared_preferences.dart';

ResultadoPartida partida({int puntos = 1000, int metros = 1500, int rozones = 8, int monedas = 30}) => ResultadoPartida(
      modo: 'infinito',
      puntos: puntos,
      metros: metros,
      rozones: rozones,
      mejorCombo: 4,
      monedas: monedas,
      usosNitro: 2,
      metrosSinNitro: 900,
      segundos: 60,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('registrar partida suma monedas, récord y progreso de misiones', () async {
    final p = Progreso.i;
    await p.cargar();
    expect(p.misiones.length, 3);
    final antes = p.monedas;
    expect(p.registrarPartida(partida(puntos: 5000)), isTrue);
    expect(p.monedas, antes + 30);
    expect(p.record(ModoJuego.infinito), 5000);
    expect(p.registrarPartida(partida(puntos: 10)), isFalse);
  });

  test('comprar y mejorar coches descuenta monedas', () async {
    final p = Progreso.i;
    await p.cargar();
    p.monedas = 3000;
    final kia = catalogoCoches.firstWhere((c) => c.id == 'kia_sportage');
    expect(p.comprar(kia), isTrue);
    expect(p.monedas, 3000 - kia.precio);
    expect(p.seleccionado, 'kia_sportage');
    expect(p.mejorar('kia_sportage', 0), isTrue);
    expect(p.mejorasDe('kia_sportage')[0], 1);
    final ferrari = catalogoCoches.firstWhere((c) => c.id == 'ferrari');
    expect(p.comprar(ferrari), isFalse);
  });

}
