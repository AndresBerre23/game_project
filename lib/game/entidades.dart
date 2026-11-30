import 'dart:ui';

class CocheTrafico {
  CocheTrafico({required this.z, required this.x, required this.vel, required this.sprite, required this.ancho, this.contrario = false}) : xObjetivo = x;

  double z;
  double x;
  double xObjetivo;
  double vel;
  final int sprite;
  final double ancho;
  final bool contrario;

  /// Tiempo restante con el intermitente encendido antes de cambiar de carril.
  double intermitente = 0;
  int dirIntermitente = 0;
  double siguienteCambio = 3;

  double? dzPrevio;
  bool tocado = false;

  // Coche lanzado por el nitro o el escudo
  bool volando = false;
  double vuelo = 0, vueloVx = 0, giro = 0;
}

enum TipoObjeto { moneda, iman, escudo, x2, nitro, cono, aceite }

class Objeto {
  Objeto(this.tipo, this.z, this.x);
  final TipoObjeto tipo;
  double z;
  double x;
  bool tomado = false;
  double vuelo = 0;

  bool get esPoder => tipo == TipoObjeto.iman || tipo == TipoObjeto.escudo || tipo == TipoObjeto.x2 || tipo == TipoObjeto.nitro;
}

class Particula {
  Particula({required this.p, required this.v, required this.vida, required this.tam, required this.color, this.gravedad = 0, this.linea = false}) : vidaMax = vida;
  Offset p;
  Offset v;
  double vida;
  final double vidaMax;
  final double tam;
  final Color color;
  final double gravedad;
  final bool linea;
}

class Popup {
  Popup(this.texto, this.p, this.color, {this.tam = 20});
  final String texto;
  Offset p;
  final Color color;
  final double tam;
  double t = 0;
}

typedef HudGira = ({
  int restante,
  double progreso,
  String objetivo1,
  String objetivo2,
  bool logrado1,
  bool logrado2,
});

/// Datos que el HUD (widgets de Flutter) muestra.
class HudDatos {
  const HudDatos({
    this.puntos = 0,
    this.metros = 0,
    this.kmh = 0,
    this.monedas = 0,
    this.combo = 1,
    this.comboT = 0,
    this.nitro = 0,
    this.nitroActivo = false,
    this.tiempo = -1,
    this.iman = 0,
    this.x2 = 0,
    this.escudo = false,
    this.escenario = '',
    this.contrario = false,
    this.gira,
  });

  final int puntos;
  final double metros;
  final double kmh;
  final int monedas;
  final int combo;
  final double comboT;
  final double nitro;
  final bool nitroActivo;
  final double tiempo;
  final double iman;
  final double x2;
  final bool escudo;
  final String escenario;
  final bool contrario;
  final HudGira? gira;
}
