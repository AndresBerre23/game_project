import 'dart:math';

/// Tipos de misión. Las "porPartida" se cumplen dentro de una sola partida.
enum TipoMision { rozonesPartida, distanciaPartida, distanciaTotal, nitroPartida, monedasPartida, sinNitroPartida, partidas, combo, puntosPartida }

class Mision {
  Mision({required this.tipo, required this.meta, required this.recompensa, this.progreso = 0, this.reclamada = false});

  final TipoMision tipo;
  final int meta;
  final int recompensa;
  int progreso;
  bool reclamada;

  bool get completada => progreso >= meta;

  bool get porPartida => switch (tipo) {
        TipoMision.distanciaTotal || TipoMision.partidas => false,
        _ => true,
      };

  String get texto => switch (tipo) {
        TipoMision.rozonesPartida => 'Haz $meta rozones en una partida',
        TipoMision.distanciaPartida => 'Recorre ${_km(meta)} en una partida',
        TipoMision.distanciaTotal => 'Recorre ${_km(meta)} en total',
        TipoMision.nitroPartida => 'Usa el nitro $meta veces en una partida',
        TipoMision.monedasPartida => 'Recoge $meta monedas en una partida',
        TipoMision.sinNitroPartida => 'Recorre ${_km(meta)} sin usar nitro',
        TipoMision.partidas => 'Juega $meta partidas',
        TipoMision.combo => 'Llega a un combo ×$meta',
        TipoMision.puntosPartida => 'Consigue $meta puntos en una partida',
      };

  static String _km(int metros) => metros >= 1000 ? '${(metros / 1000).toStringAsFixed(metros % 1000 == 0 ? 0 : 1)} km' : '$metros m';

  Map<String, dynamic> toJson() => {'t': tipo.name, 'm': meta, 'r': recompensa, 'p': progreso, 'c': reclamada};
  static Mision desdeJson(Map<String, dynamic> j) =>
      Mision(tipo: TipoMision.values.byName(j['t']), meta: j['m'], recompensa: j['r'], progreso: j['p'], reclamada: j['c']);

  /// Genera una misión nueva, más difícil según el nivel del piloto.
  static Mision nueva(int nivel, Set<TipoMision> evitar, Random rnd) {
    final tipos = TipoMision.values.where((t) => !evitar.contains(t)).toList();
    final tipo = tipos[rnd.nextInt(tipos.length)];
    final f = 1 + nivel * .35;
    int r(double base) => (base * f).round();
    return switch (tipo) {
      TipoMision.rozonesPartida => Mision(tipo: tipo, meta: r(6), recompensa: 150),
      TipoMision.distanciaPartida => Mision(tipo: tipo, meta: (r(1500) ~/ 100) * 100, recompensa: 150),
      TipoMision.distanciaTotal => Mision(tipo: tipo, meta: (r(8000) ~/ 1000) * 1000, recompensa: 250),
      TipoMision.nitroPartida => Mision(tipo: tipo, meta: r(3), recompensa: 150),
      TipoMision.monedasPartida => Mision(tipo: tipo, meta: r(25), recompensa: 150),
      TipoMision.sinNitroPartida => Mision(tipo: tipo, meta: (r(1500) ~/ 100) * 100, recompensa: 200),
      TipoMision.partidas => Mision(tipo: tipo, meta: r(4), recompensa: 120),
      TipoMision.combo => Mision(tipo: tipo, meta: min(10, r(4)), recompensa: 180),
      TipoMision.puntosPartida => Mision(tipo: tipo, meta: (r(5000) ~/ 500) * 500, recompensa: 180),
    };
  }
}

/// Resumen de una partida, usado para misiones, récords y monedas.
class ResultadoPartida {
  ResultadoPartida({
    required this.modo,
    required this.puntos,
    required this.metros,
    required this.rozones,
    required this.mejorCombo,
    required this.monedas,
    required this.usosNitro,
    required this.metrosSinNitro,
    required this.segundos,
  });

  final String modo;
  final int puntos;
  final int metros;
  final int rozones;
  final int mejorCombo;
  final int monedas;
  final int usosNitro;
  final int metrosSinNitro;
  final int segundos;
}

/// Recompensas de la racha diaria (día 1..7).
const List<int> recompensasDiarias = [100, 150, 200, 250, 300, 400, 600];
