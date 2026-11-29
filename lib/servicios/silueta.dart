import 'dart:ui';

import '../data/catalogo.dart';

/// Silueta trasera de cada tipo de carrocería.
/// Coordenadas normalizadas: x en [-0.5, 0.5] (ancho de la caja), y en [0, 1] (0 = techo, 1 = suelo).
class Silueta {
  /// Ancho / alto de la caja que contiene la silueta.
  static double aspecto(TipoCarroceria t) => switch (t) {
        TipoCarroceria.hatchback => 1.08,
        TipoCarroceria.sedan => 1.3,
        TipoCarroceria.suv => 1.05,
        TipoCarroceria.deportivo => 1.85,
      };

  /// Altura (0..1) de las luces traseras, para la línea guía.
  static double alturaLuces(TipoCarroceria t) => switch (t) {
        TipoCarroceria.hatchback => .5,
        TipoCarroceria.sedan => .52,
        TipoCarroceria.suv => .5,
        TipoCarroceria.deportivo => .45,
      };

  static List<Offset> puntos(TipoCarroceria t) {
    final (cintura, arriba, abajo) = switch (t) {
      TipoCarroceria.hatchback => (.46, .62, .86),
      TipoCarroceria.sedan => (.5, .5, .74),
      TipoCarroceria.suv => (.44, .66, .86),
      TipoCarroceria.deportivo => (.42, .3, .48),
    };
    // Mitad derecha, de abajo al centro hacia el techo.
    final mitad = <Offset>[
      const Offset(0, .93),
      const Offset(.28, .93),
      const Offset(.28, 1),
      const Offset(.43, 1),
      const Offset(.43, .93),
      const Offset(.49, .9),
      Offset(.5, cintura + .1),
      Offset(.475, cintura),
      Offset(.55, cintura - .02),
      Offset(.55, cintura - .09),
      Offset(abajo / 2, cintura - .07),
      Offset(arriba / 2 + .02, .07),
      Offset(arriba / 2 - .04, 0),
      const Offset(0, 0),
    ];
    final izquierda = mitad.reversed.skip(1).take(mitad.length - 2).map((p) => Offset(-p.dx, p.dy));
    return [...mitad, ...izquierda];
  }

  /// Silueta escalada a un rectángulo (en píxeles).
  static Path camino(TipoCarroceria t, Rect caja) {
    final pts = puntos(t);
    final p = Path();
    for (var i = 0; i < pts.length; i++) {
      final o = Offset(caja.center.dx + pts[i].dx * caja.width, caja.top + pts[i].dy * caja.height);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }
}
