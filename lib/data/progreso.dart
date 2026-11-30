import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalogo.dart';
import 'gira_neon.dart';
import 'misiones.dart';

enum ModoJuego { infinito, contrarreloj, dobleSentido }

extension ModoJuegoInfo on ModoJuego {
  String get nombre => switch (this) {
        ModoJuego.infinito => 'Infinito',
        ModoJuego.contrarreloj => 'Contrarreloj',
        ModoJuego.dobleSentido => 'Doble sentido',
      };
  String get descripcion => switch (this) {
        ModoJuego.infinito => 'Llega lo más lejos posible sin chocar.',
        ModoJuego.contrarreloj => 'Cada checkpoint suma tiempo. Chocar resta segundos.',
        ModoJuego.dobleSentido => 'Ir por el carril contrario da el doble de puntos.',
      };
}

enum TipoControl { inclinacion, tactil }

/// Personalización estética (se dibuja por código sobre cualquier coche).
class Estilo {
  Estilo({this.underglow = 0xFF2BE8FF, this.nitro = 0xFF2BE8FF, this.estela = 0xFFFF2A3A, this.matricula = '', this.pegatina = ''});
  int underglow;
  int nitro;
  int estela;
  String matricula;
  String pegatina;

  Map<String, dynamic> toJson() => {'u': underglow, 'n': nitro, 'e': estela, 'm': matricula, 'p': pegatina};
  static Estilo desdeJson(Map<String, dynamic> j) => Estilo(underglow: j['u'], nitro: j['n'], estela: j['e'], matricula: j['m'], pegatina: j['p'] ?? '');
}

/// Estado guardado del jugador. Singleton que notifica cambios a la interfaz.
class Progreso extends ChangeNotifier {
  Progreso._();
  static final Progreso i = Progreso._();

  SharedPreferences? _prefs;
  final _rnd = Random();
  static const _estrellaMeta = 0;
  final _estrellasPorEtapa = <GiraEtapa, Set<int>>{};

  int monedas = 0;
  int xp = 0;
  Map<String, int> records = {};
  Set<String> comprados = {'alto', 'predeterminado'};
  String seleccionado = 'alto';
  Map<String, List<int>> mejoras = {};
  Map<String, Estilo> estilos = {};
  List<CocheDef> personalizados = [];
  List<Mision> misiones = [];
  int metrosTotales = 0;
  int partidas = 0;
  String ultimaRecompensa = '';
  int racha = 0;
  bool tutorialVisto = false;
  ModoJuego modo = ModoJuego.infinito;

  // Ajustes
  double volMusica = .7;
  double volEfectos = .9;
  double sensibilidad = 1;
  TipoControl control = TipoControl.inclinacion;
  bool vibracion = true;

  int get nivel => 1 + xp ~/ 600;
  double get progresoNivel => (xp % 600) / 600;

  List<CocheDef> get todosLosCoches => [...catalogoCoches, ...personalizados];
  CocheDef get coche => todosLosCoches.firstWhere((c) => c.id == seleccionado, orElse: () => catalogoCoches.first);
  List<int> mejorasDe(String id) => mejoras[id] ?? [0, 0, 0];
  Estilo estiloDe(String id) => estilos.putIfAbsent(id, () => Estilo());
  int record(ModoJuego m) => records[m.name] ?? 0;

  Future<void> cargar() async {
    _prefs = await SharedPreferences.getInstance();
    _estrellasPorEtapa.clear();
    final s = _prefs!.getString('progreso');
    if (s != null) {
      try {
        _desdeJson(jsonDecode(s));
      } catch (e) {
        debugPrint('No se pudo leer el progreso: $e');
      }
    }
    while (misiones.length < 3) {
      misiones.add(Mision.nueva(nivel - 1, misiones.map((m) => m.tipo).toSet(), _rnd));
    }
  }

  void _desdeJson(Map<String, dynamic> j) {
    monedas = j['monedas'] ?? 0;
    xp = j['xp'] ?? 0;
    records = Map<String, int>.from(j['records'] ?? {});
    comprados = Set<String>.from(j['comprados'] ?? comprados);
    seleccionado = j['seleccionado'] ?? seleccionado;
    mejoras = (j['mejoras'] as Map? ?? {}).map((k, v) => MapEntry(k as String, List<int>.from(v)));
    estilos = (j['estilos'] as Map? ?? {}).map((k, v) => MapEntry(k as String, Estilo.desdeJson(Map<String, dynamic>.from(v))));
    personalizados = (j['personalizados'] as List? ?? []).map((e) => CocheDef.desdeJson(Map<String, dynamic>.from(e))).toList();
    misiones = (j['misiones'] as List? ?? []).map((e) => Mision.desdeJson(Map<String, dynamic>.from(e))).toList();
    metrosTotales = j['metrosTotales'] ?? 0;
    partidas = j['partidas'] ?? 0;
    ultimaRecompensa = j['ultimaRecompensa'] ?? '';
    racha = j['racha'] ?? 0;
    tutorialVisto = j['tutorialVisto'] ?? false;
    modo = ModoJuego.values.byName(j['modo'] ?? 'infinito');
    volMusica = (j['volMusica'] ?? volMusica).toDouble();
    volEfectos = (j['volEfectos'] ?? volEfectos).toDouble();
    sensibilidad = (j['sensibilidad'] ?? sensibilidad).toDouble();
    control = TipoControl.values.byName(j['control'] ?? 'inclinacion');
    vibracion = j['vibracion'] ?? true;
    final gira = j['giraNeon'];
    if (gira is Map) {
      for (final etapa in GiraEtapa.values) {
        final guardadas = gira[etapa.name];
        if (guardadas is List && guardadas.contains(_estrellaMeta)) {
          _estrellasPorEtapa[etapa] = {
            _estrellaMeta,
            if (guardadas.contains(1)) 1,
            if (guardadas.contains(2)) 2,
          };
        }
      }
    }
  }

  Map<String, dynamic> _toJson() => {
        'monedas': monedas,
        'xp': xp,
        'records': records,
        'comprados': comprados.toList(),
        'seleccionado': seleccionado,
        'mejoras': mejoras,
        'estilos': estilos.map((k, v) => MapEntry(k, v.toJson())),
        'personalizados': personalizados.map((c) => c.toJson()).toList(),
        'misiones': misiones.map((m) => m.toJson()).toList(),
        'metrosTotales': metrosTotales,
        'partidas': partidas,
        'ultimaRecompensa': ultimaRecompensa,
        'racha': racha,
        'tutorialVisto': tutorialVisto,
        'modo': modo.name,
        'volMusica': volMusica,
        'volEfectos': volEfectos,
        'sensibilidad': sensibilidad,
        'control': control.name,
        'vibracion': vibracion,
        'giraNeon': {
          for (final entrada in _estrellasPorEtapa.entries)
            entrada.key.name: entrada.value.toList(),
        },
      };

  Future<void> guardar() async {
    notifyListeners();
    await _prefs?.setString('progreso', jsonEncode(_toJson()));
  }

  // ------------------------------------------------------------ Gira Neón
  int estrellasEtapa(GiraEtapa etapa) => _estrellasPorEtapa[etapa]?.length ?? 0;

  int get estrellasGira => _estrellasPorEtapa.values.fold(
        0,
        (total, estrellas) => total + estrellas.length,
      );

  bool objetivoGiraLogrado(GiraEtapa etapa, int objetivo) =>
      (objetivo == 1 || objetivo == 2) &&
      (_estrellasPorEtapa[etapa]?.contains(objetivo) ?? false);

  bool _metaGiraLograda(GiraEtapa etapa) =>
      _estrellasPorEtapa[etapa]?.contains(_estrellaMeta) ?? false;

  bool etapaDesbloqueada(GiraEtapa etapa) =>
      etapa == GiraEtapa.ciudad ||
      _metaGiraLograda(GiraEtapa.values[etapa.index - 1]);

  bool get giraCompletada => GiraEtapa.values.every(_metaGiraLograda);

  /// Guarda las estrellas y monedas de una llegada. Devuelve si se ganó la estela.
  bool registrarGira(ResultadoGira resultado, {int monedasGanadas = 0}) {
    if (!resultado.meta || !etapaDesbloqueada(resultado.etapa)) return false;
    final completadaAntes = giraCompletada;
    final estrellas = _estrellasPorEtapa.putIfAbsent(resultado.etapa, () => {});
    final cantidadAntes = estrellas.length;
    estrellas.addAll({
      _estrellaMeta,
      if (resultado.objetivo1) 1,
      if (resultado.objetivo2) 2,
    });
    final desbloqueoEstela = !completadaAntes && giraCompletada;
    final premio = max(0, monedasGanadas);
    if (estrellas.length > cantidadAntes || premio > 0) {
      monedas += premio;
      guardar();
    }
    return desbloqueoEstela;
  }

  // ------------------------------------------------------------ Garaje
  bool comprar(CocheDef c) {
    if (comprados.contains(c.id) || monedas < c.precio) return false;
    monedas -= c.precio;
    comprados.add(c.id);
    seleccionado = c.id;
    guardar();
    return true;
  }

  void seleccionar(String id) {
    seleccionado = id;
    guardar();
  }

  /// Sube de nivel una mejora (0 motor, 1 nitro, 2 manejo).
  bool mejorar(String id, int tipo) {
    final m = [...mejorasDe(id)];
    if (m[tipo] >= costeMejora.length) return false;
    final coste = costeMejora[m[tipo]];
    if (monedas < coste) return false;
    monedas -= coste;
    m[tipo]++;
    mejoras[id] = m;
    guardar();
    return true;
  }

  /// Stats finales (0..1) del coche con sus mejoras.
  ({double velocidad, double aceleracion, double manejo, double nitro}) statsFinales(CocheDef c) {
    final m = mejorasDe(c.id);
    return (
      velocidad: ((c.stats.velocidad + m[0] * .5) / 12).clamp(0, 1),
      aceleracion: ((c.stats.aceleracion + m[0] * .4) / 12).clamp(0, 1),
      manejo: ((c.stats.manejo + m[2] * .6) / 12).clamp(0, 1),
      nitro: ((c.stats.nitro + m[1] * .7) / 12).clamp(0, 1),
    );
  }

  void agregarPersonalizado(CocheDef c) {
    personalizados.add(c);
    comprados.add(c.id);
    seleccionado = c.id;
    guardar();
  }

  void borrarPersonalizado(String id) {
    personalizados.removeWhere((c) => c.id == id);
    comprados.remove(id);
    if (seleccionado == id) seleccionado = 'alto';
    guardar();
  }

  // ------------------------------------------------------------ Partidas y misiones
  /// Registra una partida. Devuelve si hubo récord nuevo.
  bool registrarPartida(ResultadoPartida r) {
    final nuevoRecord = r.puntos > (records[r.modo] ?? 0);
    if (nuevoRecord) records[r.modo] = r.puntos;
    monedas += r.monedas;
    metrosTotales += r.metros;
    partidas++;
    xp += r.metros ~/ 20 + r.rozones * 5;
    for (final m in misiones.where((m) => !m.reclamada)) {
      final v = switch (m.tipo) {
        TipoMision.rozonesPartida => r.rozones,
        TipoMision.distanciaPartida => r.metros,
        TipoMision.distanciaTotal => m.progreso + r.metros,
        TipoMision.nitroPartida => r.usosNitro,
        TipoMision.monedasPartida => r.monedas,
        TipoMision.sinNitroPartida => r.metrosSinNitro,
        TipoMision.partidas => m.progreso + 1,
        TipoMision.combo => r.mejorCombo,
        TipoMision.puntosPartida => r.puntos,
      };
      m.progreso = m.porPartida ? max(m.progreso, v) : v;
    }
    guardar();
    return nuevoRecord;
  }

  void reclamarMision(Mision m) {
    if (!m.completada || m.reclamada) return;
    monedas += m.recompensa;
    xp += m.recompensa;
    final idx = misiones.indexOf(m);
    misiones[idx] = Mision.nueva(nivel - 1, misiones.map((e) => e.tipo).toSet(), _rnd);
    guardar();
  }

  // ------------------------------------------------------------ Recompensa diaria
  String _hoy() {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  bool get recompensaDisponible => ultimaRecompensa != _hoy();

  /// Día de la racha que se cobraría hoy (1..7).
  int get diaRacha {
    final ayer = DateTime.now().subtract(const Duration(days: 1));
    final esConsecutivo = ultimaRecompensa == '${ayer.year}-${ayer.month}-${ayer.day}';
    return esConsecutivo ? (racha % 7) + 1 : 1;
  }

  int cobrarRecompensa() {
    if (!recompensaDisponible) return 0;
    racha = diaRacha;
    final premio = recompensasDiarias[racha - 1];
    monedas += premio;
    ultimaRecompensa = _hoy();
    guardar();
    return premio;
  }
}
