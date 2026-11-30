import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/events.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/catalogo.dart';
import '../data/gira_neon.dart';
import '../data/misiones.dart';
import '../data/progreso.dart';
import '../servicios/audio.dart';
import 'entidades.dart';
import 'paletas.dart';
import 'pista.dart';
import 'sprites_info.dart';

part 'render.dart';

enum EstadoJuego { cuenta, corriendo, choque, fin }

/// Juego de carreras pseudo-3D. La lógica trabaja en coordenadas del mundo (carril x, distancia z);
/// el dibujo solo proyecta esas coordenadas a la pantalla, así funciona igual en cualquier tamaño.
class NitronGame extends FlameGame with KeyboardEvents {
  NitronGame({
    required this.coche,
    required this.estilo,
    required this.modo,
    required this.control,
    required this.sensibilidad,
    required this.onFin,
    this.etapa,
    int? semilla,
  })  : rnd = Random(etapa?.semilla ?? semilla),
        st = Progreso.i.statsFinales(coche) {
    indicePaleta = escenarioEn(0);
    paleta = paletas[indicePaleta];
  }

  final CocheDef coche;
  final Estilo estilo;
  final ModoJuego modo;
  final TipoControl control;
  final double sensibilidad;
  final void Function(ResultadoPartida r) onFin;
  final GiraEtapa? etapa;
  final Random rnd;
  final ({double velocidad, double aceleracion, double manejo, double nitro}) st;

  late final Pista pista = Pista(rnd, etapa: etapa);
  final hud = ValueNotifier(const HudDatos());

  // ---------------------------------------------------------------- estado
  EstadoJuego estado = EstadoJuego.cuenta;
  double cuenta = 3.4;
  double posicion = 0;
  double vel = 0;
  double jugadorX = 0;
  double inclinacion = 0;
  double giroChoque = 0;
  double tiempo = 0;
  double escalaTiempo = 1;
  double choqueT = 0;

  double puntos = 0;
  double metros = 0;
  double metrosSinNitro = 0;
  int monedas = 0;
  int combo = 1;
  int mejorCombo = 1;
  double comboT = 0;
  int rozones = 0;
  double nitro = .3;
  bool nitroActivo = false;
  int usosNitro = 0;
  double iman = 0;
  double x2 = 0;
  bool escudo = false;
  double invulnerable = 0;
  double aceiteT = 0;
  double tiempoRestante = 45;
  double siguienteCheckpoint = 1000;
  int checkpoints = 0;
  List<double> get puertas {
    final tramo = etapa;
    if (tramo != null) return [tramo.distancia * 100.0 + Mundo.jugadorZ];
    if (modo != ModoJuego.contrarreloj) return const [];
    return [
      for (var k = 0; k < 2; k++)
        (siguienteCheckpoint + k * 1000) * 100 + Mundo.jugadorZ,
    ];
  }

  ResultadoGira? resultadoGira;
  double _tiempoGira = 0;
  int _choquesGira = 0;
  bool _nitroGira = false;
  double _metrosContrarioGira = 0;
  double _mejorContrarioGira = 0;

  final List<CocheTrafico> trafico = [];
  final List<Objeto> objetos = [];
  final List<Particula> particulas = [];
  final List<Popup> popups = [];
  double _sigMonedas = 80, _sigPoder = 450, _sigObstaculo = 900;

  // Entrada
  double steerTactil = 0;
  double _steerTeclado = 0;
  double _steerInclinacion = 0;
  double? _baseInclinacion;
  final List<double> _calibracion = [];
  StreamSubscription<AccelerometerEvent>? _sensor;

  // Efectos
  double sacudida = 0;
  double destello = 0;
  double rayo = 0;
  double _sigRayo = 6;
  double cieloOffset = 0;
  double zoomNitro = 0;
  double _hudT = 0;
  Paleta paleta = paletas[0];
  int indicePaleta = 0;

  // Imágenes
  late ui.Image imgJugador;
  late SpriteInfo infoJugador;
  final List<ui.Image> imgTrafico = [];
  final List<SpriteInfo> infoTrafico = [];
  late ui.Image imgMoneda;

  late final Dibujo dib = Dibujo(Random(7));

  @override
  Color backgroundColor() => Colors.black;

  @override
  void render(Canvas canvas) {
    dibujar(canvas);
    super.render(canvas);
  }

  @override
  Future<void> onLoad() async {
    for (final a in assetsTrafico) {
      imgTrafico.add(await images.load(a));
      infoTrafico.add(spritesInfo[a] ?? const SpriteInfo());
    }
    imgMoneda = await images.load('moneda.webp');
    if (coche.archivo != null && !kIsWeb) {
      final bytes = await File(coche.archivo!).readAsBytes();
      imgJugador = await decodeImageFromList(bytes);
      infoJugador = spritePersonalizado;
    } else {
      imgJugador = await images.load(coche.asset!);
      infoJugador = spritesInfo[coche.asset] ?? const SpriteInfo();
    }
    const inicio = int.fromEnvironment('INICIO_M');
    if (kDebugMode && etapa == null && inicio > 0) {
      metros = inicio.toDouble();
      posicion = inicio * 100.0;
      pista.dificultad = metros;
      pista.asegurar((posicion / Mundo.seg).floor());
      indicePaleta = escenarioEn(metros);
      _sigMonedas = _sigPoder = _sigObstaculo = metros + 60;
    }
    _prellenarTrafico();
    if (control == TipoControl.inclinacion) {
      try {
        _sensor = accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen(_onSensor, onError: (_) {});
      } catch (_) {}
    }
  }

  @override
  void onRemove() {
    _sensor?.cancel();
    super.onRemove();
  }

  // ---------------------------------------------------------------- entrada
  void _onSensor(AccelerometerEvent e) {
    if (_baseInclinacion == null) {
      _calibracion.add(e.x);
      if (_calibracion.length >= 12) {
        _baseInclinacion = _calibracion.reduce((a, b) => a + b) / _calibracion.length;
      }
      return;
    }
    // Inclinar a la derecha da x negativo en vertical.
    final crudo = -(e.x - _baseInclinacion!);
    const zonaMuerta = .35;
    final rango = 3.2 / sensibilidad;
    double v = 0;
    if (crudo.abs() > zonaMuerta) v = ((crudo.abs() - zonaMuerta) / rango).clamp(0, 1) * crudo.sign;
    _steerInclinacion = _steerInclinacion * .6 + v * .4; // suavizado
  }

  /// Vuelve a tomar como "recto" la posición actual del teléfono.
  void recalibrar() {
    _baseInclinacion = null;
    _calibracion.clear();
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    final izq = keysPressed.contains(LogicalKeyboardKey.arrowLeft) || keysPressed.contains(LogicalKeyboardKey.keyA);
    final der = keysPressed.contains(LogicalKeyboardKey.arrowRight) || keysPressed.contains(LogicalKeyboardKey.keyD);
    _steerTeclado = (der ? 1.0 : 0.0) - (izq ? 1.0 : 0.0);
    if (event is KeyDownEvent && (event.logicalKey == LogicalKeyboardKey.space || event.logicalKey == LogicalKeyboardKey.arrowUp)) {
      activarNitro();
    }
    return KeyEventResult.handled;
  }

  // Solo en depuración: --dart-define=AUTOPILOTO=true y --dart-define=INICIO_M=5200
  static const _autopiloto = kDebugMode && bool.fromEnvironment('AUTOPILOTO');

  double _steerAutopiloto() {
    double mejorX = jugadorX, mejorLibre = -1;
    for (final x in Mundo.carriles) {
      var libre = 1e9;
      for (final c in trafico) {
        final dz = c.z - zJugador;
        if (dz > -300 && (c.x - x).abs() < .45) libre = min(libre, dz);
      }
      if (libre > mejorLibre + 400 || (libre >= mejorLibre && (x - jugadorX).abs() < (mejorX - jugadorX).abs())) {
        mejorLibre = libre;
        mejorX = x;
      }
    }
    if (puedeNitro && nitro > .6) activarNitro();
    return ((mejorX - jugadorX) * 4).clamp(-1, 1);
  }

  double get _steer {
    if (_autopiloto && etapa == null) return _steerAutopiloto();
    final t = steerTactil + _steerTeclado;
    if (t != 0) return t.clamp(-1, 1);
    return _steerInclinacion;
  }

  bool get puedeNitro => !nitroActivo && nitro >= .3 && estado == EstadoJuego.corriendo;

  void activarNitro() {
    if (!puedeNitro) return;
    nitroActivo = true;
    usosNitro++;
    if (etapa == GiraEtapa.ciudad && mejorCombo >= 4) _nitroGira = true;
    sacudida = max(sacudida, .25);
    Audio.efecto('enciende.mp3', volumen: .6);
    Audio.vibrar();
    _popup('¡NITRO!', Offset(size.x / 2, size.y * .62), Color(estilo.nitro == 0 ? 0xFF2BE8FF : estilo.nitro), tam: 30);
  }

  // ---------------------------------------------------------------- utilidades
  /// La velocidad máxima sube poco a poco durante los primeros 3 km (curva de dificultad).
  double get maxVel => Mundo.desdeKmh(160 + st.velocidad * 170) * (.62 + .38 * min(1.0, metros / 3000)) * (nitroActivo ? 1.35 : 1);
  double get pctVel => (vel / Mundo.desdeKmh(330)).clamp(0, 1.4);
  double get zJugador => posicion + Mundo.jugadorZ;
  double get anchoJugador => coche.anchoM;
  double get metrosInicio => 0;

  void _popup(String t, Offset p, Color c, {double tam = 22}) => popups.add(Popup(t, p, c, tam: tam));

  /// Índice del escenario según la distancia en metros.
  int escenarioEn(double m) => switch (etapa) {
    GiraEtapa.ciudad => 0,
    GiraEtapa.tunel => 2,
    GiraEtapa.atardecer => 1,
    null => (m ~/ 2500) % paletas.length,
  };

  bool esTunel(double zAbs) {
    if (etapa != null) return etapa == GiraEtapa.tunel;
    final m = zAbs / 100;
    return escenarioEn(m) == 2 && (m % 2500) > 120;
  }

  int get _tiempoGiraMs => (_tiempoGira * 1000).round();
  bool get _enCarrilContrario => jugadorX >= -1 && jugadorX < -.33;
  bool get _contrarioActivo =>
      modo == ModoJuego.dobleSentido &&
      (etapa == null ? jugadorX < -.33 : _enCarrilContrario);

  (bool, bool) _objetivosGira(GiraEtapa tramo) => switch (tramo) {
    GiraEtapa.ciudad => (_nitroGira, monedas >= 10),
    GiraEtapa.tunel => (
      _choquesGira == 0,
      _tiempoGiraMs <= GiraEtapa.tiempoTunel * 1000,
    ),
    GiraEtapa.atardecer => (_mejorContrarioGira >= 500, mejorCombo >= 4),
  };

  HudGira? get _hudGira {
    final tramo = etapa;
    if (tramo == null) return null;
    final (logrado1, logrado2) = _objetivosGira(tramo);
    final (objetivo1, objetivo2) = switch (tramo) {
      GiraEtapa.ciudad => (
        logrado1
            ? 'Rozones + nitro'
            : mejorCombo >= 4
            ? 'Usa el nitro'
            : 'Rozones seguidos ${combo - 1}/3',
        'Monedas ${min(monedas, 10)}/10',
      ),
      GiraEtapa.tunel => (
        _choquesGira == 0 ? 'Sin choques' : 'Choques: $_choquesGira',
        'Tiempo ${_tiempoGira.floor()}/${GiraEtapa.tiempoTunel} s',
      ),
      GiraEtapa.atardecer => (
        'Contrario ${min(_mejorContrarioGira.floor(), 500)}/500 m',
        'Combo ×${min(mejorCombo, 4)}/4',
      ),
    };
    return (
      restante: max(0, (tramo.distancia - metros).ceil()),
      progreso: (metros / tramo.distancia).clamp(0.0, 1.0),
      objetivo1: objetivo1,
      objetivo2: objetivo2,
      logrado1: tramo != GiraEtapa.tunel && logrado1,
      logrado2: tramo != GiraEtapa.tunel && logrado2,
    );
  }

  void _contarChoqueGira() {
    if (etapa == null) return;
    _choquesGira++;
    _metrosContrarioGira = 0;
  }

  // ---------------------------------------------------------------- bucle
  @override
  void update(double dt) {
    super.update(dt);
    dt = min(dt, 1 / 20);
    tiempo += dt;
    final dj = dt * escalaTiempo;

    switch (estado) {
      case EstadoJuego.cuenta:
        final antes = cuenta.ceil();
        cuenta -= dt;
        if (cuenta.ceil() != antes && cuenta > 0) Audio.efecto('next.mp3', volumen: .7);
        if (cuenta <= 0) {
          estado = EstadoJuego.corriendo;
          Audio.efecto('enciende.mp3');
          Audio.iniciarMotor();
        }
      case EstadoJuego.corriendo:
        _logica(dj);
      case EstadoJuego.choque:
        choqueT -= dt;
        vel = max(0, vel - vel * 2.5 * dj);
        posicion += vel * dj;
        giroChoque += dj * 6 * (vel / max(1, maxVel) + .2);
        _moverTrafico(dj);
        if (choqueT <= 0) _terminar();
      case EstadoJuego.fin:
        break;
    }

    _actualizarEfectos(dt, dj);

    _hudT -= dt;
    if (_hudT <= 0) {
      _hudT = .08;
      hud.value = HudDatos(
        puntos: puntos.round(),
        metros: metros,
        kmh: Mundo.kmh(vel),
        monedas: monedas,
        combo: combo,
        comboT: comboT,
        nitro: nitro,
        nitroActivo: nitroActivo,
        tiempo: etapa == null && modo == ModoJuego.contrarreloj
            ? tiempoRestante
            : -1,
        iman: iman,
        x2: x2,
        escudo: escudo,
        escenario: paleta.nombre,
        contrario: _contrarioActivo,
        gira: _hudGira,
      );
    }
  }

  void _logica(double dt) {
    final tramo = etapa;
    // Velocidad
    final fueraPista = jugadorX.abs() > 1.05;
    var objetivo = maxVel;
    if (fueraPista) objetivo *= .45;
    if (aceiteT > 0) objetivo *= .8;
    final acel = Mundo.desdeKmh(330) / (5.6 - st.aceleracion * 3.2);
    vel = vel < objetivo ? min(objetivo, vel + acel * dt) : max(objetivo, vel - acel * 1.6 * dt);
    final antes = posicion;
    posicion += vel * dt;
    if (tramo != null) {
      final zMeta = tramo.distancia * 100.0;
      if (posicion > zMeta) {
        posicion = zMeta;
        dt = (posicion - antes) / vel;
      }
      _tiempoGira += dt;
    }
    final dm = (posicion - antes) / 100;
    metros = tramo == null ? metros + dm : posicion / 100;
    if (!nitroActivo) metrosSinNitro += dm;

    // Dirección
    final seg = pista.enZ(zJugador);
    var entrada = _steer;
    if (aceiteT > 0) entrada += sin(tiempo * 14) * .9;
    final dx = dt * 2.3 * pctVel.clamp(.3, 1.1) * (.7 + st.manejo * .9);
    jugadorX += entrada * dx;
    jugadorX -= dx * pctVel * seg.curva * .3;
    jugadorX = jugadorX.clamp(-1.3, 1.3);
    inclinacion += ((entrada.clamp(-1, 1) * .075) - inclinacion) * min(1, dt * 10);
    cieloOffset += seg.curva * pctVel * dt * .012;

    // Pista y escenario
    pista.dificultad = metros;
    pista.asegurar((posicion / Mundo.seg).floor());

    // Puntos continuos
    final mult = (x2 > 0 ? 2 : 1) * (_contrarioActivo ? 2 : 1);
    puntos += dm * (.6 + Mundo.kmh(vel) / 250) * mult;

    // Combo
    if (comboT > 0) {
      comboT -= dt;
      if (comboT <= 0) combo = 1;
    }

    // Nitro
    if (nitroActivo) {
      nitro -= dt / (2.2 + st.nitro * 2.6);
      if (nitro <= 0) {
        nitro = 0;
        nitroActivo = false;
        invulnerable = .7;
      }
    }
    if (iman > 0) iman -= dt;
    if (x2 > 0) x2 -= dt;
    if (invulnerable > 0) invulnerable -= dt;
    if (aceiteT > 0) aceiteT -= dt;

    // Contrarreloj
    if (tramo == null && modo == ModoJuego.contrarreloj) {
      tiempoRestante -= dt;
      if (metros >= siguienteCheckpoint) {
        final extra = max(8, 22 - checkpoints * 1.5).round();
        tiempoRestante += extra;
        checkpoints++;
        siguienteCheckpoint += 1000;
        _popup('CHECKPOINT +${extra}s', Offset(size.x / 2, size.y * .35), const Color(0xFF39FF88), tam: 28);
        Audio.efecto('selected.mp3');
      }
      if (tiempoRestante <= 0) {
        tiempoRestante = 0;
        estado = EstadoJuego.choque;
        choqueT = .8;
        Audio.detenerMotor();
      }
    }

    if (tramo == GiraEtapa.atardecer) {
      _metrosContrarioGira = _enCarrilContrario ? _metrosContrarioGira + dm : 0;
    }
    _moverTrafico(dt);
    _generarTrafico();
    _objetos(dt);
    if (tramo == GiraEtapa.atardecer) {
      _mejorContrarioGira = max(_mejorContrarioGira, _metrosContrarioGira);
    }
    if (tramo != null && metros >= tramo.distancia) {
      _terminar();
      return;
    }

    Audio.tonoMotor(pctVel);
  }

  // ---------------------------------------------------------------- tráfico
  int get _trafficoObjetivo => (6 + metros / 350).clamp(6, 20).round();

  void _prellenarTrafico() {
    if (etapa == GiraEtapa.ciudad) {
      // Una fila corta de coches lentos permite encadenar los primeros rozones.
      for (var i = 0; i < 4; i++) {
        final sprite = rnd.nextInt(imgTrafico.length);
        trafico.add(CocheTrafico(
          z: zJugador + (105 + i * 24) * 100,
          x: Mundo.carril,
          vel: Mundo.desdeKmh(74),
          sprite: sprite,
          ancho: anchosTrafico[sprite],
        )..siguienteCambio = 12);
      }
      return;
    }
    for (var i = 0; i < 6; i++) {
      _crearCoche(posicion + Mundo.jugadorZ + (70 + i * 45 + rnd.nextDouble() * 20) * 100);
    }
  }

  void _generarTrafico() {
    var intentos = 0;
    while (trafico.length < _trafficoObjetivo && intentos++ < 4) {
      _crearCoche(posicion + Mundo.dibujo * Mundo.seg * (.85 + rnd.nextDouble() * .15));
    }
  }

  void _crearCoche(double z) {
    final contrario = modo == ModoJuego.dobleSentido && rnd.nextDouble() < .35;
    final carril = contrario ? 0 : (modo == ModoJuego.dobleSentido ? 1 + rnd.nextInt(2) : rnd.nextInt(3));
    final x = Mundo.carriles[carril];
    // Evita coches encimados y deja siempre al menos un carril libre.
    for (final c in trafico) {
      if ((c.z - z).abs() < 1600 && (c.x - x).abs() < .3) return;
    }
    final ocupados = trafico.where((c) => (c.z - z).abs() < 1100).map((c) => (c.x / Mundo.carril).round()).toSet();
    if (ocupados.length >= 2 && !ocupados.contains(carril - 1)) return;
    final i = rnd.nextInt(imgTrafico.length);
    final v = contrario ? -Mundo.desdeKmh(80 + rnd.nextDouble() * 40) : Mundo.desdeKmh(70 + rnd.nextDouble() * 60 + min(70, metros / 150));
    trafico.add(CocheTrafico(z: z, x: x, vel: v, sprite: i, ancho: anchosTrafico[i], contrario: contrario)..siguienteCambio = 2 + rnd.nextDouble() * 6);
  }

  void _moverTrafico(double dt) {
    final probCambio = (metros / 4000).clamp(0.0, .6);
    for (final c in trafico) {
      if (c.volando) {
        c.vuelo += dt;
        c.x += c.vueloVx * dt;
        c.giro += dt * 9 * c.vueloVx.sign;
        c.z += c.vel * dt;
        continue;
      }
      // Frena si alcanza a otro coche en su carril
      if (!c.contrario) {
        for (final o in trafico) {
          if (o != c && !o.volando && (o.x - c.x).abs() < .35 && o.z > c.z && o.z - c.z < 1400) c.vel = min(c.vel, o.vel);
        }
      }
      c.z += c.vel * dt;

      // Cambio de carril con intermitente
      if (!c.contrario && estado == EstadoJuego.corriendo) {
        if (c.intermitente > 0) {
          c.intermitente -= dt;
          if (c.intermitente <= 0) c.xObjetivo = (c.x + c.dirIntermitente * Mundo.carril).clamp(-Mundo.carril, Mundo.carril);
        } else {
          c.siguienteCambio -= dt;
          if (c.siguienteCambio <= 0) {
            c.siguienteCambio = 3 + rnd.nextDouble() * 6;
            if (rnd.nextDouble() < probCambio) {
              final dir = rnd.nextBool() ? 1 : -1;
              final destino = c.x + dir * Mundo.carril;
              final minimo = modo == ModoJuego.dobleSentido ? 0.0 : -Mundo.carril;
              final libre = trafico.every((o) => o == c || (o.x - destino).abs() > .3 || (o.z - c.z).abs() > 1500);
              if (destino >= minimo - .01 && destino <= Mundo.carril + .01 && libre) {
                c.intermitente = 1.3;
                c.dirIntermitente = dir;
              }
            }
          }
        }
        if ((c.xObjetivo - c.x).abs() > .001) {
          final paso = dt * .8;
          c.x += (c.xObjetivo - c.x).clamp(-paso, paso);
        }
      }

      if (estado != EstadoJuego.corriendo) continue;
      final dz = c.z - zJugador;
      final dxM = (c.x - jugadorX).abs() * Mundo.rw / 100;
      final suma = (c.ancho + anchoJugador) / 2 * .86;
      if (dz.abs() < 360 && dxM < suma && !c.tocado) {
        _golpe(c);
      } else if (c.dzPrevio != null && c.dzPrevio! > 0 && dz <= 0 && !c.tocado && dxM < suma + 1.7) {
        _rozon(c);
      }
      c.dzPrevio = dz;
    }
    trafico.removeWhere((c) => c.z < posicion - 600 || c.z > posicion + Mundo.dibujo * Mundo.seg * 1.3 || c.vuelo > 2.5);
  }

  void _rozon(CocheTrafico c) {
    rozones++;
    combo = min(10, combo + 1);
    mejorCombo = max(mejorCombo, combo);
    comboT = 4;
    final mult = x2 > 0 ? 2 : 1;
    final pts = 100 * combo * mult;
    puntos += pts;
    nitro = min(1, nitro + .13 * (.7 + st.nitro * .8));
    final p = proyectarJugador();
    _popup('¡ROZÓN! +$pts', Offset(p.dx + (c.x > jugadorX ? 60 : -60), p.dy - 120), const Color(0xFFFF2BD6));
    Audio.efecto('next.mp3', volumen: .5);
    Audio.vibrar();
  }

  void _golpe(CocheTrafico c) {
    c.tocado = true;
    _contarChoqueGira();
    final p = proyectarJugador();
    if (nitroActivo || escudo || invulnerable > 0) {
      if (!nitroActivo && invulnerable <= 0) {
        escudo = false;
        invulnerable = 1;
        _popup('¡ESCUDO!', Offset(p.dx, p.dy - 140), const Color(0xFF2BE8FF), tam: 26);
      }
      c
        ..volando = true
        ..vueloVx = (c.x >= jugadorX ? 1 : -1) * (1.5 + rnd.nextDouble())
        ..vel = vel * 1.1;
      puntos += 150;
      _chispas(Offset(p.dx, p.dy - 60), 26, const Color(0xFFFFCF3D));
      sacudida = max(sacudida, .35);
      Audio.efecto('choque.mp3', volumen: .6);
      Audio.vibrar();
      return;
    }
    if (etapa != null || modo == ModoJuego.contrarreloj) {
      vel *= .3;
      if (etapa == null) tiempoRestante = max(0, tiempoRestante - 3);
      invulnerable = 1.6;
      combo = 1;
      c.z = zJugador + 500;
      _popup(
        etapa == null ? '-3s' : '¡GOLPE!',
        Offset(p.dx, p.dy - 140),
        const Color(0xFFFF2A3A),
        tam: 30,
      );
      _chispas(Offset(p.dx, p.dy - 60), 30, const Color(0xFFFF8A3D));
      sacudida = .6;
      Audio.efecto('choque.mp3');
      Audio.vibrar(fuerte: true);
      return;
    }
    _chocar(c);
  }

  void _chocar(CocheTrafico c) {
    estado = EstadoJuego.choque;
    choqueT = 1.5;
    escalaTiempo = .3;
    destello = 1;
    sacudida = 1;
    c
      ..volando = true
      ..vueloVx = (c.x >= jugadorX ? 1 : -1) * 1.2
      ..vel = vel * .9;
    final p = proyectarJugador();
    _chispas(Offset(p.dx, p.dy - 50), 60, const Color(0xFFFF8A3D));
    _chispas(Offset(p.dx, p.dy - 50), 30, const Color(0xFFFFFFFF));
    _humo(Offset(p.dx, p.dy - 40));
    Audio.detenerMotor();
    Audio.efecto('choque.mp3');
    Audio.vibrar(fuerte: true);
  }

  void _terminar() {
    estado = EstadoJuego.fin;
    escalaTiempo = 1;
    final tramo = etapa;
    if (tramo == null) {
      Audio.efecto('gameover.mp3', volumen: .8);
    } else {
      final meta = metros >= tramo.distancia;
      final (objetivo1, objetivo2) = _objetivosGira(tramo);
      resultadoGira = ResultadoGira(
        etapa: tramo,
        meta: meta,
        objetivo1: meta && objetivo1,
        objetivo2: meta && objetivo2,
        tiempoMs: _tiempoGiraMs,
      );
    }
    onFin(ResultadoPartida(
      modo: modo.name,
      puntos: puntos.round(),
      metros: metros.round(),
      rozones: rozones,
      mejorCombo: mejorCombo,
      monedas: monedas,
      usosNitro: usosNitro,
      metrosSinNitro: metrosSinNitro.round(),
      segundos: (tramo == null ? tiempo : _tiempoGira).round(),
    ));
  }

  // ---------------------------------------------------------------- objetos
  void _objetos(double dt) {
    final lejos = posicion + Mundo.dibujo * Mundo.seg * .9;
    if (metros >= _sigMonedas) {
      _sigMonedas = metros + 120 + rnd.nextDouble() * 160;
      final x = Mundo.carriles[rnd.nextInt(3)];
      final n = 5 + rnd.nextInt(4);
      for (var i = 0; i < n; i++) {
        objetos.add(Objeto(TipoObjeto.moneda, lejos + i * 600, x));
      }
    }
    if (metros >= _sigPoder) {
      _sigPoder = metros + 500 + rnd.nextDouble() * 400;
      const poderes = [TipoObjeto.iman, TipoObjeto.escudo, TipoObjeto.x2, TipoObjeto.nitro];
      objetos.add(Objeto(poderes[rnd.nextInt(poderes.length)], lejos, Mundo.carriles[rnd.nextInt(3)]));
    }
    if (metros >= _sigObstaculo) {
      _sigObstaculo = metros + max(160, 420 - metros / 40) + rnd.nextDouble() * 200;
      final x = Mundo.carriles[rnd.nextInt(3)];
      if (rnd.nextDouble() < .55) {
        objetos.add(Objeto(TipoObjeto.cono, lejos, x - .12));
        objetos.add(Objeto(TipoObjeto.cono, lejos + 250, x + .12));
      } else {
        objetos.add(Objeto(TipoObjeto.aceite, lejos, x));
      }
    }

    final p = proyectarJugador();
    for (final o in objetos) {
      if (o.tomado) {
        o.vuelo += dt;
        continue;
      }
      final dz = o.z - zJugador;
      if (o.tipo == TipoObjeto.moneda && iman > 0 && dz < 5000 && dz > -200) {
        o.x += (jugadorX - o.x) * min(1, dt * 6);
      }
      final dxM = (o.x - jugadorX).abs() * Mundo.rw / 100;
      final radio = o.tipo == TipoObjeto.aceite ? 1.6 : (o.tipo == TipoObjeto.cono ? .35 : .7);
      if (dz.abs() < 250 && dxM < anchoJugador / 2 + radio) {
        o.tomado = true;
        switch (o.tipo) {
          case TipoObjeto.moneda:
            monedas++;
            nitro = min(1, nitro + .01);
            Audio.efecto('next.mp3', volumen: .25);
            _chispas(Offset(p.dx, p.dy - 70), 6, const Color(0xFFFFCF3D));
          case TipoObjeto.iman:
            iman = 10;
            _popup('IMÁN', Offset(p.dx, p.dy - 150), const Color(0xFFFF2BD6), tam: 26);
            Audio.efecto('selected.mp3');
          case TipoObjeto.escudo:
            escudo = true;
            _popup('ESCUDO', Offset(p.dx, p.dy - 150), const Color(0xFF2BE8FF), tam: 26);
            Audio.efecto('selected.mp3');
          case TipoObjeto.x2:
            x2 = 10;
            _popup('PUNTOS ×2', Offset(p.dx, p.dy - 150), const Color(0xFFFFCF3D), tam: 26);
            Audio.efecto('selected.mp3');
          case TipoObjeto.nitro:
            nitro = min(1, nitro + .5);
            _popup('+NITRO', Offset(p.dx, p.dy - 150), const Color(0xFF2BE8FF), tam: 26);
            Audio.efecto('selected.mp3');
          case TipoObjeto.cono:
            _contarChoqueGira();
            if (!nitroActivo && invulnerable <= 0) {
              vel *= .75;
              combo = 1;
              comboT = 0;
              sacudida = max(sacudida, .3);
              Audio.efecto('choque.mp3', volumen: .35);
              Audio.vibrar();
            }
            _chispas(Offset(p.dx, p.dy - 40), 12, const Color(0xFFFF8A3D));
          case TipoObjeto.aceite:
            if (!nitroActivo) {
              aceiteT = 1.3;
              _popup('¡ACEITE!', Offset(p.dx, p.dy - 150), Colors.white, tam: 24);
              Audio.vibrar();
            }
        }
      }
    }
    objetos.removeWhere((o) => o.z < posicion || (o.tomado && o.vuelo > .8));
  }

  // ---------------------------------------------------------------- efectos
  void _chispas(Offset p, int n, Color color) {
    for (var i = 0; i < n; i++) {
      final a = rnd.nextDouble() * pi * 2, v = 120 + rnd.nextDouble() * 420;
      particulas.add(Particula(p: p, v: Offset(cos(a) * v, sin(a) * v - 120), vida: .4 + rnd.nextDouble() * .6, tam: 2 + rnd.nextDouble() * 3, color: color, gravedad: 600, linea: true));
    }
  }

  void _humo(Offset p) {
    for (var i = 0; i < 18; i++) {
      particulas.add(Particula(
          p: p + Offset(rnd.nextDouble() * 60 - 30, 0),
          v: Offset(rnd.nextDouble() * 60 - 30, -60 - rnd.nextDouble() * 80),
          vida: 1 + rnd.nextDouble(),
          tam: 6 + rnd.nextDouble() * 8,
          color: const Color(0x993A3346)));
    }
  }

  void _actualizarEfectos(double dt, double dj) {
    for (final p in particulas) {
      p.vida -= dj;
      p.v = Offset(p.v.dx, p.v.dy + p.gravedad * dj);
      p.p += p.v * dj;
    }
    particulas.removeWhere((p) => p.vida <= 0);
    for (final p in popups) {
      p.t += dt;
      p.p += Offset(0, -40 * dt);
    }
    popups.removeWhere((p) => p.t > 1.2);
    sacudida = max(0, sacudida - dt * 1.8);
    destello = max(0, destello - dt * 2.5);
    rayo = max(0, rayo - dt * 3);
    zoomNitro += ((nitroActivo ? 1 : 0) - zoomNitro) * min(1, dt * 4);

    // Partículas del nitro
    if (nitroActivo && estado == EstadoJuego.corriendo) {
      final p = proyectarJugador();
      final c = Color(estilo.nitro == 0 ? 0xFF2BE8FF : estilo.nitro);
      for (final s in [-1, 1]) {
        particulas.add(Particula(
            p: Offset(p.dx + s * anchoPxJugador * .14, p.dy - anchoPxJugador * .08),
            v: Offset(rnd.nextDouble() * 40 - 20, 260 + rnd.nextDouble() * 120),
            vida: .25,
            tam: 3 + rnd.nextDouble() * 3,
            color: c));
      }
    }

    // Escenario según la distancia (con transición suave)
    final idx = escenarioEn(metros);
    final enZona = metros % 2500;
    if (etapa == null && enZona < 150 && metros > 2500) {
      paleta = Paleta.lerp(paletas[(idx - 1 + paletas.length) % paletas.length], paletas[idx], enZona / 150);
    } else {
      paleta = paletas[idx];
    }
    if (idx != indicePaleta) {
      indicePaleta = idx;
      _popup(paletas[idx].nombre.toUpperCase(), Offset(size.x / 2, size.y * .3), const Color(0xFF2BE8FF), tam: 26);
    }
    if (paleta.lluvia) {
      _sigRayo -= dt;
      if (_sigRayo <= 0) {
        rayo = 1;
        _sigRayo = 5 + rnd.nextDouble() * 7;
      }
    }
  }

  // ---------------------------------------------------------------- control externo
  void pausar() {
    if (paused) return;
    pauseEngine();
    Audio.pausarMotor();
  }

  void reanudar() {
    resumeEngine();
    Audio.reanudarMotor();
  }
}
