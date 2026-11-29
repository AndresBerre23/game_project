import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../data/catalogo.dart';
import 'silueta.dart';

/// Datos para procesar una imagen de coche (se ejecuta en un isolate con `compute`).
class TrabajoImagen {
  TrabajoImagen({required this.bytes, required this.tipo, this.caja, this.taparPlaca = false, this.estiloNeon = true});

  final Uint8List bytes;
  final TipoCarroceria tipo;

  /// Zona de la silueta en fracciones de la imagen (solo fotos de cámara).
  final ({double l, double t, double w, double h})? caja;
  final bool taparPlaca;
  final bool estiloNeon;
}

/// Quita el fondo, recorta al coche, aplica el estilo y devuelve un PNG de máx. 512 px.
/// Devuelve null si no se encontró un coche.
Uint8List? procesarImagenCoche(TrabajoImagen t) {
  var im = img.decodeImage(t.bytes);
  if (im == null) return null;
  im = img.bakeOrientation(im);
  im = im.convert(numChannels: 4);

  // 1) Recorte a la zona de la silueta (fotos) y tamaño de trabajo.
  if (t.caja != null) {
    final c = t.caja!;
    final x = (c.l * im.width).round().clamp(0, im.width - 1);
    final y = (c.t * im.height).round().clamp(0, im.height - 1);
    final w = (c.w * im.width).round().clamp(1, im.width - x);
    final h = (c.h * im.height).round().clamp(1, im.height - y);
    im = img.copyCrop(im, x: x, y: y, width: w, height: h);
  }
  if (max(im.width, im.height) > 900) {
    im = im.width >= im.height ? img.copyResize(im, width: 900) : img.copyResize(im, height: 900);
  }
  final w = im.width, h = im.height;

  // 2) Máscara de la silueta (ligeramente agrandada) y núcleo que nunca se borra.
  List<bool>? dentro;
  List<bool>? nucleo;
  if (t.caja != null) {
    dentro = _rasterizar(t.tipo, w, h, 1.06);
    nucleo = _rasterizar(t.tipo, w, h, .72);
  }

  // 3) Fondo: relleno por inundación desde los bordes, comparando con el vecino y con el color del borde.
  final fondo = List<bool>.filled(w * h, false);
  final cola = Queue<int>();
  final bordeProm = _promedioBorde(im);
  void semilla(int x, int y) {
    final i = y * w + x;
    if (!fondo[i]) {
      fondo[i] = true;
      cola.add(i);
    }
  }

  for (var x = 0; x < w; x++) {
    semilla(x, 0);
    semilla(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    semilla(0, y);
    semilla(w - 1, y);
  }
  final tolVecino = t.caja != null ? 18.0 : 26.0;
  final tolBorde = t.caja != null ? 70.0 : 95.0;
  while (cola.isNotEmpty) {
    final i = cola.removeFirst();
    final x = i % w, y = i ~/ w;
    final p = im.getPixel(x, y);
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      final j = ny * w + nx;
      if (fondo[j] || (nucleo != null && nucleo[j])) continue;
      final q = im.getPixel(nx, ny);
      if (q.a < 20 || (_dist(p, q) < tolVecino && _distC(q, bordeProm) < tolBorde)) {
        fondo[j] = true;
        cola.add(j);
      }
    }
  }

  // 4) Aplica la máscara final.
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      final fuera = fondo[i] || (dentro != null && !dentro[i]);
      if (fuera) im.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }
  _quitarIslas(im);

  // 5) Recorte al coche.
  var minX = w, minY = h, maxX = -1, maxY = -1;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (im.getPixel(x, y).a > 0) {
        minX = min(minX, x);
        maxX = max(maxX, x);
        minY = min(minY, y);
        maxY = max(maxY, y);
      }
    }
  }
  if (maxX < 0 || (maxX - minX) < w * .2) return null;
  im = img.copyCrop(im, x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1);

  // 6) Estilo y matrícula.
  if (t.estiloNeon) _estiloNeon(im);
  if (t.taparPlaca) _taparPlaca(im);
  _suavizarBorde(im);

  if (im.width > 512) im = img.copyResize(im, width: 512, interpolation: img.Interpolation.average);
  return Uint8List.fromList(img.encodePng(im));
}

List<bool> _rasterizar(TipoCarroceria tipo, int w, int h, double escala) {
  final mascara = img.Image(width: w, height: h, numChannels: 1);
  final pts = Silueta.puntos(tipo)
      .map((p) => img.Point(w / 2 + p.dx * w * escala, h / 2 + (p.dy - .5) * h * escala))
      .toList();
  img.fillPolygon(mascara, vertices: pts, color: img.ColorUint8.rgb(255, 255, 255));
  return List.generate(w * h, (i) => mascara.getPixel(i % w, i ~/ w).r > 0);
}

({double r, double g, double b}) _promedioBorde(img.Image im) {
  double r = 0, g = 0, b = 0;
  var n = 0;
  void sumar(int x, int y) {
    final p = im.getPixel(x, y);
    r += p.r;
    g += p.g;
    b += p.b;
    n++;
  }

  for (var x = 0; x < im.width; x += 4) {
    sumar(x, 0);
    sumar(x, im.height - 1);
  }
  for (var y = 0; y < im.height; y += 4) {
    sumar(0, y);
    sumar(im.width - 1, y);
  }
  return (r: r / n, g: g / n, b: b / n);
}

double _dist(img.Pixel a, img.Pixel b) => sqrt(pow(a.r - b.r, 2) + pow(a.g - b.g, 2) + pow(a.b - b.b, 2));
double _distC(img.Pixel a, ({double r, double g, double b}) c) => sqrt(pow(a.r - c.r, 2) + pow(a.g - c.g, 2) + pow(a.b - c.b, 2));

/// Elimina manchas sueltas: se queda con la zona opaca más grande.
void _quitarIslas(img.Image im) {
  final w = im.width, h = im.height;
  final etiqueta = List<int>.filled(w * h, 0);
  var mejor = 0, mejorTam = 0, actual = 0;
  for (var i = 0; i < w * h; i++) {
    if (etiqueta[i] != 0 || im.getPixel(i % w, i ~/ w).a == 0) continue;
    actual++;
    var tam = 0;
    final cola = Queue<int>()..add(i);
    etiqueta[i] = actual;
    while (cola.isNotEmpty) {
      final k = cola.removeFirst();
      tam++;
      final x = k % w, y = k ~/ w;
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = x + dx, ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        final j = ny * w + nx;
        if (etiqueta[j] == 0 && im.getPixel(nx, ny).a > 0) {
          etiqueta[j] = actual;
          cola.add(j);
        }
      }
    }
    if (tam > mejorTam) {
      mejorTam = tam;
      mejor = actual;
    }
  }
  for (var i = 0; i < w * h; i++) {
    if (etiqueta[i] != 0 && etiqueta[i] != mejor) im.setPixelRgba(i % w, i ~/ w, 0, 0, 0, 0);
  }
}

/// Menos colores, más saturación y contorno neón: así una foto encaja con el estilo del juego.
void _estiloNeon(img.Image im) {
  for (final p in im) {
    if (p.a == 0) continue;
    final gris = (p.r + p.g + p.b) / 3;
    num ajustar(num c) => (((gris + (c - gris) * 1.35) / 36).round() * 36).clamp(0, 255);
    p
      ..r = ajustar(p.r)
      ..g = ajustar(p.g)
      ..b = ajustar(p.b);
  }
  final w = im.width, h = im.height;
  for (var pasada = 0; pasada < 2; pasada++) {
    final borde = <int>[];
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (im.getPixel(x, y).a == 0) continue;
        final esBorde = x == 0 || y == 0 || x == w - 1 || y == h - 1 || im.getPixel(x - 1, y).a == 0 || im.getPixel(x + 1, y).a == 0 || im.getPixel(x, y - 1).a == 0 || im.getPixel(x, y + 1).a == 0;
        if (esBorde) borde.add(y * w + x);
      }
    }
    for (final i in borde) {
      im.setPixelRgba(i % w, i ~/ w, pasada == 0 ? 43 : 255, pasada == 0 ? 232 : 43, pasada == 0 ? 255 : 214, 255);
    }
  }
}

void _taparPlaca(img.Image im) {
  final pw = (im.width * .3).round(), ph = max(10, (im.width * .075).round());
  final x = (im.width - pw) ~/ 2, y = (im.height * .76).round();
  img.fillRect(im, x1: x, y1: y, x2: x + pw, y2: y + ph, color: img.ColorRgba8(242, 242, 236, 255), radius: 3);
  img.drawRect(im, x1: x, y1: y, x2: x + pw, y2: y + ph, color: img.ColorRgba8(80, 80, 80, 255));
  final fuente = ph > 30 ? img.arial24 : img.arial14;
  img.drawString(im, 'NITRON', font: fuente, x: x + pw ~/ 2 - (fuente == img.arial24 ? 44 : 26), y: y + (ph - (fuente == img.arial24 ? 24 : 14)) ~/ 2, color: img.ColorRgba8(20, 20, 20, 255));
}

void _suavizarBorde(img.Image im) {
  final w = im.width, h = im.height;
  final cambiar = <int>[];
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      if (im.getPixel(x, y).a == 0) continue;
      var vacios = 0;
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        if (im.getPixel(x + dx, y + dy).a == 0) vacios++;
      }
      if (vacios >= 2) cambiar.add(y * w + x);
    }
  }
  for (final i in cambiar) {
    im.getPixel(i % w, i ~/ w).a = 150;
  }
}

/// Texto del prompt para generar el coche con cualquier IA.
String promptCoche({required String modelo, required String color, required TipoCarroceria tipo, required String detalles}) {
  final m = modelo.trim().isEmpty ? 'un coche ${tipo.nombre.toLowerCase()}' : modelo.trim();
  final c = color.trim().isEmpty ? '' : ' de color ${color.trim()}';
  final d = detalles.trim().isEmpty ? '' : ' Detalles a conservar: ${detalles.trim()}.';
  return 'Dibuja $m$c visto exactamente desde atrás, centrado y simétrico, con la cámara ligeramente elevada (unos 20 grados). '
      'Estilo ilustración plana de videojuego, colores vivos, contornos limpios, luces traseras rojas encendidas. '
      'El coche debe ocupar todo el encuadre. Fondo de UN SOLO color liso (gris claro), sin sombras en el suelo, sin texto ni marcas de agua.$d '
      'Si te adjunto una foto, usa ese coche como referencia (mismo modelo, color, pegatinas y emblemas).';
}
