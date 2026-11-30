import 'dart:math';
import 'dart:ui';

import '../data/gira_neon.dart';

/// Constantes del mundo. 100 unidades = 1 metro.
class Mundo {
  static const double seg = 200; // largo de un segmento (2 m)
  static const double rw = 525; // medio ancho de la carretera (3 carriles de 3,5 m)
  static const double camH = 800; // altura de la cámara
  static const double jugadorZ = camH; // distancia cámara → coche del jugador
  static const int rumble = 3; // segmentos por banda de color
  static const int dibujo = 170; // segmentos visibles
  static const double carril = 2 / 3; // centro de los carriles laterales (en unidades de rw)
  static const List<double> carriles = [-carril, 0, carril];
  static double kmh(double v) => v / 100 * 3.6;
  static double desdeKmh(double k) => k / 3.6 * 100;
}

class Segmento {
  int indice = 0;
  double y1 = 0, y2 = 0;
  double curva = 0;
  bool tunel = false;

  // Proyección del frame actual (p1 = cerca, p2 = lejos)
  double x1 = 0, sy1 = 0, w1 = 0, s1 = 0;
  double x2 = 0, sy2 = 0, w2 = 0, s2 = 0;
}

/// Pista infinita: los segmentos se guardan en un búfer circular y se generan por delante.
class Pista {
  Pista(this._rnd, {this.etapa}) {
    for (var i = 0; i < n; i++) {
      _buf[i] = Segmento();
    }
    _recto(30, 0);
    asegurar(0);
  }

  static const int n = 900;
  final Random _rnd;
  final GiraEtapa? etapa;
  final List<Segmento?> _buf = List.filled(n, null);
  int _siguiente = 0;
  double _ultimaY = 0;
  int _tunelRestante = 0;

  /// Distancia total recorrida usada para dificultad de curvas.
  double dificultad = 0;

  /// Si está activo, los próximos segmentos generados son de túnel.
  bool modoTunel = false;

  Segmento at(int indiceAbs) => _buf[indiceAbs % n]!;
  Segmento enZ(double z) => at((z / Mundo.seg).floor());

  /// Genera segmentos hasta tener suficientes por delante del índice actual.
  void asegurar(int indiceActual) {
    final giro = etapa;
    while (_siguiente < indiceActual + n - 200) {
      if (giro == null) {
        _pieza();
      } else {
        _piezaGira(giro);
      }
    }
  }

  void _agregar(double curva, double y) {
    final s = at(_siguiente);
    s
      ..indice = _siguiente
      ..curva = curva
      ..y1 = _ultimaY
      ..y2 = y
      ..tunel = modoTunel || _tunelRestante > 0;
    if (_tunelRestante > 0) _tunelRestante--;
    _ultimaY = y;
    _siguiente++;
  }

  static double _easeIn(double a, double b, double p) => a + (b - a) * pow(p, 2);
  static double _easeInOut(double a, double b, double p) => a + (b - a) * ((-cos(p * pi) / 2) + 0.5);

  void _tramo(int entrada, int mantener, int salida, double curva, double alto) {
    final inicioY = _ultimaY, finY = inicioY + alto * Mundo.seg;
    final total = entrada + mantener + salida;
    for (var i = 0; i < entrada; i++) {
      _agregar(_easeIn(0, curva, i / entrada), _easeInOut(inicioY, finY, i / total));
    }
    for (var i = 0; i < mantener; i++) {
      _agregar(curva, _easeInOut(inicioY, finY, (entrada + i) / total));
    }
    for (var i = 0; i < salida; i++) {
      _agregar(_easeInOut(curva, 0, i / salida), _easeInOut(inicioY, finY, (entrada + mantener + i) / total));
    }
  }

  void _recto(int largo, double alto) => _tramo(largo ~/ 3, largo - 2 * (largo ~/ 3), largo ~/ 3, 0, alto);

  void _piezaGira(GiraEtapa etapa) {
    // La recta final deja que la meta aparezca delante del coche con tiempo.
    final rectaFinal = ((etapa.distancia - 180) * 100 / Mundo.seg).floor();
    if (_siguiente >= rectaFinal) {
      _recto(80, 0);
      return;
    }
    final pieza = (_siguiente - 30) ~/ 80;
    final lado = pieza.isEven ? 1.0 : -1.0;
    final (curva, alto) = switch (etapa) {
      GiraEtapa.ciudad => switch (pieza % 4) {
        0 => (.85, 1.0),
        1 => (0.0, 0.0),
        2 => (-.75, -1.0),
        _ => (0.0, 0.0),
      },
      GiraEtapa.tunel => (.33 * lado, 6.0 * lado),
      GiraEtapa.atardecer => (1.35 * lado, 2.5 * lado),
    };
    final largo = min(80, rectaFinal - _siguiente);
    final transicion = largo ~/ 4;
    _tramo(transicion, largo - 2 * transicion, transicion, curva, alto);
  }

  void _pieza() {
    // Las curvas y colinas se vuelven más fuertes con la distancia.
    final f = (0.45 + dificultad / 12000).clamp(0.45, 1.0);
    final colina = (_rnd.nextDouble() * 2 - 1) * 40 * f;
    final curva = (_rnd.nextDouble() * 2 - 1) * 4.2 * f;
    switch (_rnd.nextInt(6)) {
      case 0:
        _recto(40 + _rnd.nextInt(40), 0);
      case 1:
        _recto(40 + _rnd.nextInt(30), colina);
      case 2:
        _tramo(20, 30 + _rnd.nextInt(40), 20, curva, 0);
      case 3:
        _tramo(20, 20 + _rnd.nextInt(30), 20, curva, colina);
      case 4:
        _tramo(15, 20, 15, curva, 0);
        _tramo(15, 20, 15, -curva, colina * .5);
      default:
        _tramo(25, 25, 25, 0, -_ultimaY / Mundo.seg * .6); // vuelve hacia el nivel del suelo
    }
  }

  /// Altura interpolada de la pista en la posición z.
  double alturaEn(double z) {
    final s = enZ(z);
    final p = (z % Mundo.seg) / Mundo.seg;
    return lerpDouble(s.y1, s.y2, p)!;
  }
}
