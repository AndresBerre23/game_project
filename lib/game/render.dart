part of 'nitron_game.dart';

/// Dibujo pseudo-3D: carretera por franjas proyectadas, sprites escalados por profundidad y efectos.
class Dibujo {
  final Paint relleno = Paint()..isAntiAlias = false;
  final Paint suave = Paint();
  final Paint imagen = Paint()..filterQuality = FilterQuality.medium;
  final Path camino = Path();
  final List<Offset> estrellas;
  final List<double> montanas;
  final List<Rect> edificios;
  final List<Offset> lluvia;
  final List<double> lineasVel;

  // Proyección del frame
  double p = 1, hy = 0, suelo = 0, cx = 0, camX = 0;

  Dibujo(Random r)
      : estrellas = List.generate(70, (_) => Offset(r.nextDouble(), r.nextDouble() * .9)),
        montanas = List.generate(24, (i) => .02 + r.nextDouble() * .09),
        edificios = List.generate(26, (i) => Rect.fromLTWH(r.nextDouble(), 0, .018 + r.nextDouble() * .03, .02 + r.nextDouble() * .1)),
        lluvia = List.generate(140, (_) => Offset(r.nextDouble(), r.nextDouble())),
        lineasVel = List.generate(26, (_) => r.nextDouble() * pi * 2);
}

extension RenderNitron on NitronGame {
  double get anchoPxJugador => anchoJugador * 100 * dib.p / Mundo.camH / infoJugador.cuerpo;

  /// Punto de la pantalla donde toca el suelo el coche del jugador.
  Offset proyectarJugador() {
    final x = dib.cx + (jugadorX * Mundo.rw - dib.camX) * dib.p / Mundo.camH;
    return Offset(x, dib.suelo);
  }

  void dibujar(Canvas canvas) {
    final w = size.x, h = size.y;
    if (w <= 0 || h <= 0) return;
    final d = dib;
    d.p = min(.945 * w, .46 * h) * (1 + .07 * zoomNitro);
    d.suelo = h * .865;
    d.hy = d.suelo - d.p;
    d.cx = w / 2;
    d.camX = jugadorX * Mundo.rw * .78;
    final pal = paleta;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), d.relleno..color = pal.niebla);
    canvas.save();
    if (sacudida > 0) {
      final a = sacudida * sacudida * 14;
      canvas.translate((rnd.nextDouble() - .5) * a, (rnd.nextDouble() - .5) * a);
    }
    _cielo(canvas, w, h, pal);
    _carretera(canvas, w, h, pal);
    _jugador(canvas);
    _particulas(canvas);
    if (pal.lluvia) _lluvia(canvas, w, h);
    if (pctVel > .8 || nitroActivo) _lineasVelocidad(canvas, w, h);
    canvas.restore();

    for (final p in popups) {
      final a = (1 - p.t / 1.2).clamp(0.0, 1.0);
      _texto(canvas, p.texto, p.p, p.tam * (1 + (p.t < .15 ? (.15 - p.t) * 3 : 0)), Colors.white.withValues(alpha: a), brillo: p.color.withValues(alpha: a));
    }
    if (estado == EstadoJuego.cuenta) {
      final n = cuenta.ceil();
      final t = cuenta - cuenta.floor();
      _texto(canvas, n > 0 ? '$n' : '¡YA!', Offset(w / 2, h * .38), (n > 0 ? 90 : 70) * (1 + t * .3), Colors.white, brillo: const Color(0xFFFF2BD6));
    }
    if (destello > 0) canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.white.withValues(alpha: destello * .7));
    if (rayo > 0) canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFCFE6FF).withValues(alpha: rayo * .35));
    if (aceiteT > 0) canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF000000).withValues(alpha: .15));
  }

  // ---------------------------------------------------------------- cielo
  void _cielo(Canvas canvas, double w, double h, Paleta pal) {
    final d = dib;
    final hy = d.hy;
    final rect = Rect.fromLTWH(0, 0, w, hy + 2);
    canvas.drawRect(rect, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, hy), [pal.cielo1, pal.cielo2, pal.cielo3], [0, .6, 1]));
    if (!pal.tunel) {
      final est = Paint()..color = Colors.white.withValues(alpha: pal.lluvia ? .15 : .6);
      for (final e in d.estrellas) {
        canvas.drawRect(Rect.fromLTWH(e.dx * w, e.dy * hy * .7, 1.3, 1.3), est);
      }
      // Sol con franjas
      final r = min(w, h) * .2;
      final solX = ((w / 2 - cieloOffset * w * .3 + w * .3) % (w * 1.6) + w * 1.6) % (w * 1.6) - w * .3;
      final sol = Offset(solX, hy - r * .25);
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, w, hy));
      canvas.drawCircle(sol, r * 1.15, Paint()..color = pal.sol2.withValues(alpha: .35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28));
      canvas.drawCircle(sol, r, Paint()..shader = ui.Gradient.linear(sol - Offset(0, r), sol + Offset(0, r), [pal.sol1, pal.sol2]));
      for (var i = 0; i < 7; i++) {
        final y = sol.dy - r * .05 + i * r * .14;
        canvas.drawRect(Rect.fromLTWH(sol.dx - r, y, r * 2, 1.5 + i * 1.4), Paint()..color = Color.lerp(pal.cielo2, pal.cielo3, (y / hy).clamp(0, 1))!);
      }
      canvas.restore();
    }
    // Montañas (paralaje)
    final off = (cieloOffset * w * .6) % (w * 2);
    final path = Path()..moveTo(-off - w * 2, hy);
    for (var rep = -1; rep <= 1; rep++) {
      for (var i = 0; i < d.montanas.length; i++) {
        path.lineTo(rep * w * 2 - off + i * w * 2 / d.montanas.length, hy - d.montanas[i] * h);
      }
    }
    path
      ..lineTo(w * 3, hy)
      ..close();
    canvas.drawPath(path, Paint()..color = pal.montana);
    if (!pal.tunel) {
      canvas.drawPath(path, Paint()..color = pal.montanaBorde..style = PaintingStyle.stroke..strokeWidth = 1.3);
      // Edificios
      final offE = (cieloOffset * w * .9) % w;
      final ed = Paint()..color = pal.montana;
      final ven = Paint()..color = pal.montanaBorde.withValues(alpha: .8);
      for (final b in d.edificios) {
        final bx = ((b.left * w * 1.2 - offE) % (w * 1.2)) - w * .1;
        final bw = b.width * w, bh = b.height * h;
        if ((bx + bw / 2 - w / 2).abs() > w * .32) continue;
        canvas.drawRect(Rect.fromLTWH(bx, hy - bh, bw, bh), ed);
        for (var j = 0; j < bh / 7; j++) {
          if ((j * 7 + b.left * 100).toInt() % 3 == 0) canvas.drawRect(Rect.fromLTWH(bx + bw * .3, hy - bh + 3 + j * 6, 1.4, 1.4), ven);
        }
      }
    }
  }

  // ---------------------------------------------------------------- carretera
  void _carretera(Canvas canvas, double w, double h, Paleta pal) {
    final d = dib;
    final base = pista.enZ(posicion);
    final pct = (posicion % Mundo.seg) / Mundo.seg;
    final camY = pista.alturaEn(zJugador) + Mundo.camH;
    var x = 0.0;
    var dx = -(base.curva * pct);
    var maxY = h;
    final segs = <Segmento>[];

    for (var n = 0; n < Mundo.dibujo; n++) {
      final s = pista.at(base.indice + n);
      var z1 = s.indice * Mundo.seg - posicion;
      var z2 = z1 + Mundo.seg;
      if (z2 <= 20) {
        x += dx;
        dx += s.curva;
        continue;
      }
      z1 = max(20, z1);
      z2 = max(21, z2);
      s.s1 = 1 / z1;
      s.s2 = 1 / z2;
      s.x1 = d.cx + (x - d.camX) * s.s1 * d.p;
      s.x2 = d.cx + (x + dx - d.camX) * s.s2 * d.p;
      s.sy1 = d.hy + (camY - s.y1) * s.s1 * d.p;
      s.sy2 = d.hy + (camY - s.y2) * s.s2 * d.p;
      s.w1 = Mundo.rw * s.s1 * d.p;
      s.w2 = Mundo.rw * s.s2 * d.p;
      x += dx;
      dx += s.curva;
      if (s.sy2 < s.sy1 && s.sy2 < maxY) {
        maxY = s.sy2;
        segs.add(s);
      }
    }

    // Sprites ordenados de lejos a cerca
    final sprites = <(double, Object)>[
      for (final c in trafico) (c.z, c),
      for (final o in objetos) (o.z, o),
      for (final z in puertas) (z, z),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    var k = 0;

    final total = segs.length;
    for (var i = total - 1; i >= 0; i--) {
      final s = segs[i];
      final niebla = pow(((s.indice - base.indice) / Mundo.dibujo).clamp(0.0, 1.0), 1.5) * .9;
      _segmento(canvas, w, s, pal, niebla.toDouble());
      final zIni = s.indice * Mundo.seg;
      final zFin = zIni + Mundo.seg;
      while (k < sprites.length && sprites[k].$1 >= zIni) {
        final (z, obj) = sprites[k];
        k++;
        // Solo se proyectan los objetos del segmento que se está dibujando.
        if (z >= zFin) continue;
        final pc = (z - zIni) / Mundo.seg;
        if (obj is CocheTrafico) {
          _cocheTrafico(canvas, obj, s, pc, niebla.toDouble());
        } else if (obj is Objeto) {
          _objeto(canvas, obj, s, pc);
        } else {
          _puerta(canvas, s, pc);
        }
      }
    }
  }

  void _segmento(Canvas canvas, double w, Segmento s, Paleta pal, double niebla) {
    final d = dib;
    final banda = (s.indice ~/ Mundo.rumble) % 2 == 0;
    Color c(Color col) => Color.lerp(col, pal.niebla, niebla)!;
    final r = d.relleno;
    final tunel = esTunel(s.indice * Mundo.seg);

    // Suelo
    r.color = c(banda ? pal.suelo1 : pal.suelo2);
    canvas.drawRect(Rect.fromLTRB(0, s.sy2, w, s.sy1 + 1), r);
    // Rejilla neón
    final grid = d.suave
      ..color = c(pal.rejilla).withValues(alpha: (1 - niebla) * .8)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    if (s.indice % 5 == 0) canvas.drawLine(Offset(0, s.sy1), Offset(w, s.sy1), grid);
    final path = d.camino..reset();
    for (final f in const [1.7, 2.5, 3.6, 5.2, 7.5, 11.0]) {
      path
        ..moveTo(s.x1 - s.w1 * f, s.sy1)
        ..lineTo(s.x2 - s.w2 * f, s.sy2)
        ..moveTo(s.x1 + s.w1 * f, s.sy1)
        ..lineTo(s.x2 + s.w2 * f, s.sy2);
    }
    canvas.drawPath(path, grid);
    d.suave.style = PaintingStyle.fill;

    // Bordes (rumble)
    final r1 = s.w1 * .09, r2 = s.w2 * .09;
    r.color = c(banda ? pal.borde1 : pal.borde2);
    _poligono(canvas, s.x1 - s.w1 - r1, s.sy1, s.x1 - s.w1, s.sy1, s.x2 - s.w2, s.sy2, s.x2 - s.w2 - r2, s.sy2, r);
    _poligono(canvas, s.x1 + s.w1, s.sy1, s.x1 + s.w1 + r1, s.sy1, s.x2 + s.w2 + r2, s.sy2, s.x2 + s.w2, s.sy2, r);
    // Asfalto
    r.color = c(banda ? pal.asfalto1 : pal.asfalto2);
    _poligono(canvas, s.x1 - s.w1, s.sy1, s.x1 + s.w1, s.sy1, s.x2 + s.w2, s.sy2, s.x2 - s.w2, s.sy2, r);
    // Líneas de carril
    if ((s.indice ~/ (Mundo.rumble * 2)) % 2 == 0) {
      r.color = c(pal.linea);
      final l1 = max(.6, s.w1 * .022), l2 = max(.5, s.w2 * .022);
      for (final f in const [-1 / 3, 1 / 3]) {
        final a = s.x1 + s.w1 * f * 2, b = s.x2 + s.w2 * f * 2;
        _poligono(canvas, a - l1, s.sy1, a + l1, s.sy1, b + l2, s.sy2, b - l2, s.sy2, r);
      }
    }
    // Arcos del túnel
    if (tunel && s.indice % 8 == 0 && niebla < .8) {
      final alto = 1300 * s.s1 * dib.p;
      final arco = Rect.fromLTRB(s.x1 - s.w1 * 1.6, s.sy1 - alto, s.x1 + s.w1 * 1.6, s.sy1);
      final grosor = max(1.0, 45 * s.s1 * dib.p);
      canvas.drawRect(arco, Paint()
        ..color = c(pal.rejilla).withValues(alpha: 1 - niebla)
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..maskFilter = MaskFilter.blur(BlurStyle.solid, grosor));
      canvas.drawRect(Rect.fromLTRB(arco.left, arco.top - grosor * 2, arco.right, arco.top), Paint()..color = c(const Color(0xFF05030C)));
    }
  }

  void _poligono(Canvas canvas, double x1, double y1, double x2, double y2, double x3, double y3, double x4, double y4, Paint p) {
    final path = dib.camino..reset();
    path
      ..moveTo(x1, y1)
      ..lineTo(x2, y2)
      ..lineTo(x3, y3)
      ..lineTo(x4, y4)
      ..close();
    canvas.drawPath(path, p);
  }

  // ---------------------------------------------------------------- sprites
  ({double x, double y, double w, double s}) _puntoEn(Segmento sp, double pc, double xMundo) {
    final w = ui.lerpDouble(sp.w1, sp.w2, pc)!;
    return (x: ui.lerpDouble(sp.x1, sp.x2, pc)! + xMundo * w, y: ui.lerpDouble(sp.sy1, sp.sy2, pc)!, w: w, s: ui.lerpDouble(sp.s1, sp.s2, pc)!);
  }

  void _cocheTrafico(Canvas canvas, CocheTrafico c, Segmento sp, double pc, double niebla) {
    final pt = _puntoEn(sp, pc, c.x);
    final img = imgTrafico[c.sprite];
    final info = infoTrafico[c.sprite];
    final anchoPx = c.ancho * 100 / Mundo.rw * pt.w / info.cuerpo;
    if (anchoPx < 2) return;
    final altoPx = anchoPx * img.height / img.width;
    final paint = dib.imagen..colorFilter = niebla > .05 ? ColorFilter.mode(paleta.niebla.withValues(alpha: niebla * .85), BlendMode.srcATop) : null;
    canvas.save();
    canvas.translate(pt.x, pt.y - c.vuelo * altoPx * 2.2 + c.vuelo * c.vuelo * altoPx * 1.6);
    if (c.volando) canvas.rotate(c.giro);
    canvas.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), Rect.fromLTWH(-anchoPx / 2, -altoPx * info.suelo, anchoPx, altoPx), paint);
    dib.imagen.colorFilter = null;
    // Intermitente
    if (c.intermitente > 0 && (tiempo * 4).floor() % 2 == 0) {
      canvas.drawCircle(Offset(c.dirIntermitente * anchoPx * .42, -altoPx * .45), max(2, anchoPx * .06), Paint()..color = const Color(0xFFFFA020)..maskFilter = MaskFilter.blur(BlurStyle.normal, max(2, anchoPx * .05)));
    }
    // Coches en sentido contrario: faros encendidos
    if (c.contrario) {
      final faro = Paint()..color = Colors.white..maskFilter = MaskFilter.blur(BlurStyle.normal, max(2, anchoPx * .08));
      for (final s in [-1, 1]) {
        canvas.drawCircle(Offset(s * anchoPx * .3, -altoPx * .32), max(2, anchoPx * .08), faro);
      }
      canvas.drawOval(Rect.fromCenter(center: Offset(0, -altoPx * .05), width: anchoPx * 1.4, height: altoPx * .25), Paint()..color = const Color(0x55FFFFDD)..maskFilter = MaskFilter.blur(BlurStyle.normal, anchoPx * .12));
    }
    canvas.restore();
  }

  void _objeto(Canvas canvas, Objeto o, Segmento sp, double pc) {
    final pt = _puntoEn(sp, pc, o.x);
    final m = pt.w / Mundo.rw * 100; // píxeles por metro
    if (m < .5) return;
    final alfa = o.tomado ? (1 - o.vuelo / .8).clamp(0.0, 1.0) : 1.0;
    final sube = o.tomado ? o.vuelo * 120 : 0.0;
    switch (o.tipo) {
      case TipoObjeto.moneda:
        final t = .75 * m;
        final giro = cos(tiempo * 5 + o.z * .01).abs() * .8 + .2;
        final rect = Rect.fromCenter(center: Offset(pt.x, pt.y - m * .7 - sin(tiempo * 4 + o.z) * m * .08 - sube), width: t * giro, height: t);
        canvas.drawImageRect(imgMoneda, Rect.fromLTWH(0, 0, imgMoneda.width.toDouble(), imgMoneda.height.toDouble()), rect, Paint()..color = Colors.white.withValues(alpha: alfa)..filterQuality = FilterQuality.medium);
      case TipoObjeto.cono:
        final ch = .8 * m, cw = .5 * m;
        canvas.save();
        canvas.translate(pt.x + (o.tomado ? o.vuelo * 200 : 0), pt.y - sube);
        if (o.tomado) canvas.rotate(o.vuelo * 8);
        final cono = Path()
          ..moveTo(-cw / 2, 0)
          ..lineTo(cw / 2, 0)
          ..lineTo(cw * .08, -ch)
          ..lineTo(-cw * .08, -ch)
          ..close();
        canvas.drawPath(cono, Paint()..color = const Color(0xFFFF6A1A).withValues(alpha: alfa));
        canvas.drawRect(Rect.fromLTRB(-cw * .3, -ch * .55, cw * .3, -ch * .4), Paint()..color = Colors.white.withValues(alpha: alfa));
        canvas.drawRect(Rect.fromLTRB(-cw * .62, -ch * .06, cw * .62, 0), Paint()..color = const Color(0xFF331100).withValues(alpha: alfa));
        canvas.restore();
      case TipoObjeto.aceite:
        final ow = 2.4 * m;
        final r = Rect.fromCenter(center: Offset(pt.x, pt.y - ow * .04), width: ow, height: ow * .16);
        canvas.drawOval(r, Paint()..color = const Color(0xF0050508));
        final reflejo = ui.Gradient.linear(
          r.centerLeft,
          r.centerRight,
          const [
            Color(0x002BE8FF),
            Color(0x66FF2BD6),
            Color(0x6639FF88),
            Color(0x00FFCF3D),
          ],
          const [0, 1 / 3, 2 / 3, 1],
        );
        canvas.drawOval(r.deflate(ow * .05), Paint()..shader = reflejo);
      default:
        final radio = .55 * m;
        final c = Offset(pt.x, pt.y - m * 1.0 - sin(tiempo * 3) * m * .1 - sube);
        final (col, txt) = switch (o.tipo) {
          TipoObjeto.iman => (const Color(0xFFFF2BD6), 'U'),
          TipoObjeto.escudo => (const Color(0xFF2BE8FF), '◆'),
          TipoObjeto.x2 => (const Color(0xFFFFCF3D), '×2'),
          _ => (const Color(0xFF39FF88), 'N'),
        };
        canvas.drawCircle(c, radio * 1.4, Paint()..color = col.withValues(alpha: .35 * alfa)..maskFilter = MaskFilter.blur(BlurStyle.normal, radio * .6));
        canvas.drawCircle(c, radio, Paint()..color = const Color(0xFF0B0620).withValues(alpha: .85 * alfa));
        canvas.drawCircle(c, radio, Paint()..color = col.withValues(alpha: alfa)..style = PaintingStyle.stroke..strokeWidth = max(1, radio * .16));
        if (radio > 5) _texto(canvas, txt, c, radio * 1.05, Colors.white.withValues(alpha: alfa), brillo: col);
    }
  }

  void _puerta(Canvas canvas, Segmento sp, double pc) {
    final pt = _puntoEn(sp, pc, 0);
    final m = pt.w / Mundo.rw * 100;
    final alto = 6 * m, mitad = pt.w * 1.2;
    final col = etapa == null
        ? const Color(0xFF39FF88)
        : const Color(0xFFFFD677);
    final linea = Paint()
      ..color = col
      ..strokeWidth = max(1.5, m * .25)
      ..style = PaintingStyle.stroke
      ..maskFilter = MaskFilter.blur(BlurStyle.solid, max(1, m * .2));
    canvas.drawLine(Offset(pt.x - mitad, pt.y), Offset(pt.x - mitad, pt.y - alto), linea);
    canvas.drawLine(Offset(pt.x + mitad, pt.y), Offset(pt.x + mitad, pt.y - alto), linea);
    final banner = Rect.fromLTRB(pt.x - mitad, pt.y - alto - m * 1.2, pt.x + mitad, pt.y - alto);
    canvas.drawRect(banner, Paint()..color = const Color(0xDD0B0620));
    canvas.drawRect(banner, linea);
    if (m > 3) {
      _texto(
        canvas,
        etapa == null ? 'CHECKPOINT' : 'META',
        banner.center,
        m * .8,
        Colors.white,
        brillo: col,
      );
    }
  }

  // ---------------------------------------------------------------- jugador
  void _jugador(Canvas canvas) {
    final pt = proyectarJugador();
    final anchoPx = anchoPxJugador;
    final img = imgJugador;
    final altoPx = anchoPx * img.height / img.width;
    final rebote = estado == EstadoJuego.corriendo ? sin(tiempo * 38) * pctVel * 1.1 + (jugadorX.abs() > 1.05 ? sin(tiempo * 60) * 2.5 : 0) : 0.0;
    final cuerpoPx = anchoPx * infoJugador.cuerpo;

    // Luz bajo el coche
    if (estilo.underglow != 0) {
      final c = Color(estilo.underglow);
      canvas.drawOval(Rect.fromCenter(center: Offset(pt.dx, pt.dy - 2), width: cuerpoPx * 1.15, height: cuerpoPx * .22),
          Paint()..color = c.withValues(alpha: .9)..maskFilter = MaskFilter.blur(BlurStyle.normal, cuerpoPx * .09));
    }
    // Estela de las luces traseras
    if (estilo.estela != 0 && pctVel > .45 && estado == EstadoJuego.corriendo) {
      final c = Color(estilo.estela);
      final a = ((pctVel - .45) * 1.4).clamp(0.0, .55);
      final trazo = Paint()
        ..strokeWidth = cuerpoPx * .065
        ..strokeCap = StrokeCap.round;
      for (final s in [-1, 1]) {
        final ini = Offset(pt.dx + s * cuerpoPx * .38, pt.dy - altoPx * .45);
        final fin = Offset(ini.dx - inclinacion * 300, size.y);
        trazo.shader = ui.Gradient.linear(
          ini,
          fin,
          [c.withValues(alpha: a), c.withValues(alpha: 0)],
        );
        canvas.drawLine(ini, fin, trazo);
      }
    }
    // Llamas del nitro
    if (nitroActivo) {
      final c = Color(estilo.nitro == 0 ? 0xFF2BE8FF : estilo.nitro);
      for (final s in [-1, 1]) {
        final base = Offset(pt.dx + s * cuerpoPx * .14, pt.dy - altoPx * .1);
        final largo = cuerpoPx * (.35 + rnd.nextDouble() * .15);
        final r = Rect.fromCenter(center: base + Offset(0, largo * .45), width: cuerpoPx * .11, height: largo);
        canvas.drawOval(r.inflate(cuerpoPx * .04), Paint()..color = c.withValues(alpha: .7)..maskFilter = MaskFilter.blur(BlurStyle.normal, cuerpoPx * .05));
        canvas.drawOval(r.deflate(cuerpoPx * .025), Paint()..color = Colors.white);
      }
    }

    canvas.save();
    canvas.translate(pt.dx, pt.dy + rebote);
    canvas.rotate(inclinacion + giroChoque);
    final dst = Rect.fromLTWH(-anchoPx / 2, -altoPx * infoJugador.suelo, anchoPx, altoPx);
    final pintura = Paint()..filterQuality = FilterQuality.medium;
    if (invulnerable > 0 && !nitroActivo && (tiempo * 12).floor() % 2 == 0) pintura.color = Colors.white.withValues(alpha: .45);
    canvas.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), dst, pintura);

    // Matrícula personalizada
    final placa = infoJugador.placa;
    if (estilo.matricula.isNotEmpty && placa != null) {
      final r = Rect.fromLTRB(dst.left + placa.left * dst.width, dst.top + placa.top * dst.height, dst.left + placa.right * dst.width, dst.top + placa.bottom * dst.height);
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height * .15)), Paint()..color = const Color(0xFFF2F2EC));
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height * .15)), Paint()..color = const Color(0xFF555555)..style = PaintingStyle.stroke..strokeWidth = .6);
      _texto(canvas, estilo.matricula, r.center, r.height * .72, const Color(0xFF141414), maxAncho: r.width * .94);
    }
    // Pegatina
    final peg = infoJugador.pegatina;
    if (estilo.pegatina.isNotEmpty && peg != null) {
      final c = Offset(dst.left + peg.dx * dst.width, dst.top + peg.dy * dst.height);
      final tp = _tp(estilo.pegatina, dst.height * .07, Colors.white);
      final r = Rect.fromCenter(center: c, width: tp.width + dst.height * .04, height: tp.height + dst.height * .01);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(2)), Paint()..color = const Color(0xFFFF2BD6));
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }
    canvas.restore();

    // Escudo
    if (escudo) {
      final a = .25 + sin(tiempo * 5) * .1;
      final c = Offset(pt.dx, pt.dy - altoPx * .45);
      final hex = Path();
      for (var i = 0; i < 6; i++) {
        final ang = pi / 6 + i * pi / 3;
        final p = c + Offset(cos(ang) * anchoPx * .65, sin(ang) * altoPx * .75);
        i == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
      }
      hex.close();
      canvas.drawPath(hex, Paint()..color = const Color(0xFF2BE8FF).withValues(alpha: a * .5));
      canvas.drawPath(hex, Paint()..color = const Color(0xFF2BE8FF).withValues(alpha: a * 2)..style = PaintingStyle.stroke..strokeWidth = 2..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3));
    }
  }

  // ---------------------------------------------------------------- efectos
  void _particulas(Canvas canvas) {
    final p = Paint();
    for (final q in particulas) {
      final a = (q.vida / q.vidaMax).clamp(0.0, 1.0);
      p.color = q.color.withValues(alpha: a * q.color.a);
      if (q.linea) {
        p.strokeWidth = q.tam * .6;
        canvas.drawLine(q.p, q.p - q.v * .03, p);
      } else {
        canvas.drawCircle(q.p, q.tam * (q.color.r < .3 ? (2 - a) : 1), p);
      }
    }
  }

  void _lluvia(Canvas canvas, double w, double h) {
    final p = Paint()
      ..color = const Color(0x88BFDFFF)
      ..strokeWidth = 1.2;
    for (final g in dib.lluvia) {
      final y = ((g.dy + tiempo * 1.6) % 1) * h;
      final x = ((g.dx - tiempo * .15) % 1) * w;
      canvas.drawLine(Offset(x, y), Offset(x - 6, y + 22), p);
    }
  }

  void _lineasVelocidad(Canvas canvas, double w, double h) {
    final c = Offset(w / 2, dib.hy + (dib.suelo - dib.hy) * .25);
    final fuerza = nitroActivo ? 1.0 : ((pctVel - .8) * 3).clamp(0.0, .6);
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .25 * fuerza)
      ..strokeWidth = 1.6;
    for (var i = 0; i < dib.lineasVel.length; i++) {
      final a = dib.lineasVel[i];
      final f = (tiempo * 2.5 + i * .37) % 1;
      final r1 = w * (.3 + f * .7), r2 = r1 + w * .18 * fuerza;
      canvas.drawLine(c + Offset(cos(a) * r1, sin(a) * r1), c + Offset(cos(a) * r2, sin(a) * r2), p);
    }
  }

  TextPainter _tp(String t, double tam, Color color, {Color? brillo}) {
    return TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontSize: tam,
          fontWeight: FontWeight.w900,
          color: color,
          shadows: brillo == null ? null : [Shadow(color: brillo, blurRadius: tam * .4), Shadow(color: brillo, blurRadius: tam * .9)],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
  }

  void _texto(Canvas canvas, String t, Offset centro, double tam, Color color, {Color? brillo, double? maxAncho}) {
    final tp = _tp(t, tam, color, brillo: brillo);
    final mitad = Offset(tp.width / 2, tp.height / 2);
    if (maxAncho != null && tp.width > maxAncho) {
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.scale(maxAncho / tp.width);
      tp.paint(canvas, -mitad);
      canvas.restore();
    } else {
      tp.paint(canvas, centro - mitad);
    }
    tp.dispose();
  }
}
