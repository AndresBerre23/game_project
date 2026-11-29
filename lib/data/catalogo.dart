/// Catálogo de coches del garaje.
library;

/// Características base de un coche (escala 1..10).
class Stats {
  const Stats({required this.velocidad, required this.aceleracion, required this.manejo, required this.nitro});
  final double velocidad;
  final double aceleracion;
  final double manejo;
  final double nitro;
}

enum TipoCarroceria { hatchback, sedan, suv, deportivo }

extension TipoCarroceriaNombre on TipoCarroceria {
  String get nombre => switch (this) {
        TipoCarroceria.hatchback => 'Hatchback',
        TipoCarroceria.sedan => 'Sedán',
        TipoCarroceria.suv => 'SUV',
        TipoCarroceria.deportivo => 'Deportivo',
      };
}

class CocheDef {
  const CocheDef({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.anchoM,
    required this.stats,
    required this.tipo,
    this.asset,
    this.archivo,
    this.personalizado = false,
  });

  final String id;
  final String nombre;
  final int precio;

  /// Ancho real del coche en metros (para escalar y para colisiones).
  final double anchoM;
  final Stats stats;
  final TipoCarroceria tipo;

  /// Ruta dentro de assets/images/ (coches del juego).
  final String? asset;

  /// Archivo local (coches creados por el usuario).
  final String? archivo;
  final bool personalizado;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'anchoM': anchoM,
        'tipo': tipo.name,
        'archivo': archivo,
      };

  static CocheDef desdeJson(Map<String, dynamic> j) => CocheDef(
        id: j['id'],
        nombre: j['nombre'],
        precio: 0,
        anchoM: (j['anchoM'] as num).toDouble(),
        stats: const Stats(velocidad: 6, aceleracion: 6, manejo: 6, nitro: 6),
        tipo: TipoCarroceria.values.byName(j['tipo']),
        archivo: j['archivo'],
        personalizado: true,
      );
}

const List<CocheDef> catalogoCoches = [
  CocheDef(id: 'alto', nombre: 'Chevrolet Alto', precio: 0, anchoM: 1.50, tipo: TipoCarroceria.hatchback, asset: 'coches/alto.webp', stats: Stats(velocidad: 4, aceleracion: 5, manejo: 8, nitro: 6)),
  CocheDef(id: 'predeterminado', nombre: 'Crossover', precio: 0, anchoM: 1.76, tipo: TipoCarroceria.suv, asset: 'coches/predeterminado.webp', stats: Stats(velocidad: 5, aceleracion: 5, manejo: 6, nitro: 5)),
  CocheDef(id: 'kia_sportage', nombre: 'Kia Sportage', precio: 1200, anchoM: 1.86, tipo: TipoCarroceria.suv, asset: 'coches/kia_sportage.webp', stats: Stats(velocidad: 6, aceleracion: 5, manejo: 5, nitro: 7)),
  CocheDef(id: 'mazda', nombre: 'Mazda CX-3', precio: 2500, anchoM: 1.78, tipo: TipoCarroceria.hatchback, asset: 'coches/mazda.webp', stats: Stats(velocidad: 6, aceleracion: 7, manejo: 7, nitro: 6)),
  CocheDef(id: 'lambo', nombre: 'Lambo Roadster', precio: 6000, anchoM: 2.02, tipo: TipoCarroceria.deportivo, asset: 'coches/lambo.webp', stats: Stats(velocidad: 9, aceleracion: 8, manejo: 6, nitro: 7)),
  CocheDef(id: 'ferrari', nombre: 'Ferrari', precio: 8000, anchoM: 2.00, tipo: TipoCarroceria.deportivo, asset: 'coches/ferrari.webp', stats: Stats(velocidad: 9, aceleracion: 9, manejo: 7, nitro: 6)),
  CocheDef(id: 'lambo_neon', nombre: 'Lambo Neón', precio: 12000, anchoM: 1.96, tipo: TipoCarroceria.deportivo, asset: 'coches/lambo_neon.webp', stats: Stats(velocidad: 10, aceleracion: 9, manejo: 7, nitro: 9)),
];

/// Coches que aparecen como tráfico.
const List<String> assetsTrafico = [
  'coches/alto.webp',
  'coches/predeterminado.webp',
  'coches/kia_sportage.webp',
  'coches/mazda.webp',
  'coches/ferrari.webp',
  'coches/lambo.webp',
  'coches/lambo_neon.webp',
];
const List<double> anchosTrafico = [1.50, 1.76, 1.86, 1.78, 2.00, 2.02, 1.96];

/// Mejoras: 0..4 niveles. Coste por nivel.
const List<int> costeMejora = [300, 700, 1400, 2600];
const List<String> nombresMejora = ['Motor', 'Nitro', 'Manejo'];

/// Colores disponibles para la personalización (ARGB).
const List<int> coloresNeon = [0xFF2BE8FF, 0xFFFF2BD6, 0xFF39FF88, 0xFFFFCF3D, 0xFFFF2A3A, 0xFF7A3CFF, 0xFFFFFFFF, 0x00000000];
const List<String> pegatinas = ['', 'NITRON', 'CATO', '#1', 'TURBO', 'NEÓN'];
