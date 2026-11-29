import 'dart:ui';

/// Posiciones dentro de cada sprite (fracciones 0..1 del ancho/alto de la imagen).
class SpriteInfo {
  const SpriteInfo({this.placa, this.pegatina, this.cuerpo = .9, this.suelo = .955});

  /// Dónde dibujar una matrícula personalizada.
  final Rect? placa;

  /// Dónde dibujar la pegatina (esquina del vidrio trasero).
  final Offset? pegatina;

  /// Ancho de la carrocería respecto al ancho de la imagen (la imagen incluye espejos y sombra).
  final double cuerpo;

  /// Altura de la línea del suelo respecto al alto de la imagen.
  final double suelo;
}

const Map<String, SpriteInfo> spritesInfo = {
  'coches/alto.webp': SpriteInfo(placa: Rect.fromLTRB(0.354, 0.722, 0.646, 0.820), pegatina: Offset(0.266, 0.174), cuerpo: 0.889, suelo: .957),
  'coches/predeterminado.webp': SpriteInfo(placa: Rect.fromLTRB(0.367, 0.563, 0.631, 0.657), pegatina: Offset(0.246, 0.210), cuerpo: 0.902, suelo: .963),
  'coches/kia_sportage.webp': SpriteInfo(placa: Rect.fromLTRB(0.353, 0.554, 0.646, 0.642), pegatina: Offset(0.256, 0.198), cuerpo: 0.907, suelo: .965),
  'coches/mazda.webp': SpriteInfo(placa: Rect.fromLTRB(0.388, 0.744, 0.612, 0.833), pegatina: Offset(0.267, 0.127), cuerpo: 0.904, suelo: .955),
  'coches/ferrari.webp': SpriteInfo(placa: Rect.fromLTRB(0.408, 0.712, 0.591, 0.806), pegatina: Offset(0.426, 0.104), cuerpo: 0.917, suelo: .943),
  'coches/lambo.webp': SpriteInfo(placa: Rect.fromLTRB(0.409, 0.746, 0.591, 0.844), pegatina: Offset(0.182, 0.300), cuerpo: 0.918, suelo: .942),
  'coches/lambo_neon.webp': SpriteInfo(placa: Rect.fromLTRB(0.406, 0.696, 0.593, 0.785), pegatina: Offset(0.220, 0.349), cuerpo: 0.915, suelo: .947),
};

/// Para coches personalizados: la imagen está recortada al coche.
const SpriteInfo spritePersonalizado = SpriteInfo(cuerpo: .96, suelo: .985);
