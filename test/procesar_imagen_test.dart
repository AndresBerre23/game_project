import 'package:flutter_test/flutter_test.dart';
import 'package:game_project/data/catalogo.dart';
import 'package:game_project/servicios/procesar_imagen.dart';
import 'package:image/image.dart' as img;

void main() {
  test('quita un fondo liso y recorta al coche', () {
    // Imagen de 400x300 con fondo gris y un "coche" rojo en el centro.
    final im = img.Image(width: 400, height: 300);
    img.fill(im, color: img.ColorRgb8(200, 200, 205));
    img.fillRect(im, x1: 100, y1: 80, x2: 300, y2: 240, color: img.ColorRgb8(200, 20, 30));
    final png = img.encodePng(im);
    final r = procesarImagenCoche(TrabajoImagen(bytes: png, tipo: TipoCarroceria.sedan, estiloNeon: false));
    expect(r, isNotNull);
    final out = img.decodePng(r!)!;
    expect(out.width, closeTo(201, 3));
    expect(out.height, closeTo(161, 3));
    expect(out.getPixel(out.width ~/ 2, out.height ~/ 2).a, 255);
  });

  test('sin coche devuelve null', () {
    final im = img.Image(width: 200, height: 200);
    img.fill(im, color: img.ColorRgb8(240, 240, 240));
    expect(procesarImagenCoche(TrabajoImagen(bytes: img.encodePng(im), tipo: TipoCarroceria.suv)), isNull);
  });

  test('el prompt incluye modelo, color y detalles', () {
    final t = promptCoche(modelo: 'Chevrolet Alto', color: 'blanco', tipo: TipoCarroceria.hatchback, detalles: 'pegatina CATO');
    expect(t, contains('Chevrolet Alto'));
    expect(t, contains('blanco'));
    expect(t, contains('pegatina CATO'));
    expect(t, contains('desde atrás'));
  });
}
