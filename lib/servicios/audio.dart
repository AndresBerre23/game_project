import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/progreso.dart';

/// Música, efectos y vibración, respetando los ajustes del jugador.
class Audio {
  static final _musica = FlameAudio.bgm..audioPlayer.positionUpdater = null;
  static final _contexto = AudioContextConfig(
    focus: AudioContextConfigFocus.mixWithOthers,
  ).build();
  static String? _musicaActual;
  static AudioPlayer? _motor;
  static double _tasaMotor = 1;
  static int _generacionMotor = 0;
  static bool _motorPausado = false;
  static int _efectosActivos = 0;
  static const _maxEfectosActivos = 12;
  static const _esperaMaximaEfecto = Duration(seconds: 5);

  static Future<void> precargar() async {
    try {
      await FlameAudio.audioCache.loadAll(['MusicaFondo.mp3', 'corriendo.mp3', 'Motor.mp3', 'choque.mp3', 'gameover.mp3', 'next.mp3', 'selected.mp3', 'enciende.mp3']);
    } catch (e) {
      debugPrint('Audio no disponible: $e');
    }
  }

  static Future<void> musica(String archivo) async {
    final vol = Progreso.i.volMusica;
    if (_musicaActual == archivo && _musica.isPlaying) {
      _musica.audioPlayer.setVolume(vol);
      return;
    }
    _musicaActual = archivo;
    try {
      await _musica.stop();
      if (vol > 0) await _musica.play(archivo, volume: vol);
    } catch (e) {
      debugPrint('No se pudo reproducir $archivo: $e');
    }
  }

  static void detenerMusica() {
    _musicaActual = null;
    _musica.stop();
  }

  static void pausarMusica() => _musica.pause();
  static void reanudarMusica() {
    if (_musicaActual != null && Progreso.i.volMusica > 0) _musica.resume();
  }

  static void efecto(String archivo, {double volumen = 1}) {
    final v = Progreso.i.volEfectos * volumen;
    if (v <= 0 || _efectosActivos >= _maxEfectosActivos) return;
    unawaited(_reproducirEfecto(archivo, v));
  }

  static AudioPlayer _crearReproductor() => AudioPlayer()
    ..audioCache = FlameAudio.audioCache
    ..positionUpdater = null;

  static Future<void> _reproducirEfecto(String archivo, double volumen) async {
    final reproductor = _crearReproductor();
    _efectosActivos++;
    StreamSubscription<void>? fin;
    try {
      final terminado = Completer<void>();
      fin = reproductor.onPlayerComplete.listen(
        (_) {
          if (!terminado.isCompleted) terminado.complete();
        },
        onError: (Object _) {
          if (!terminado.isCompleted) terminado.complete();
        },
      );
      await reproductor.setAudioContext(_contexto);
      // Android solo emite el fin de reproducción en modo mediaPlayer.
      await reproductor.play(
        AssetSource(archivo),
        volume: volumen,
        mode: PlayerMode.mediaPlayer,
      );
      await terminado.future.timeout(_esperaMaximaEfecto, onTimeout: () {});
    } catch (e) {
      debugPrint('Efecto $archivo falló: $e');
    } finally {
      await fin?.cancel().catchError((_) {});
      await _liberar(reproductor);
      _efectosActivos--;
    }
  }

  static Future<void> iniciarMotor() async {
    final volumen = Progreso.i.volEfectos * .35;
    if (volumen <= 0 || _motor != null) return;
    final generacion = ++_generacionMotor;
    final motor = _crearReproductor();
    try {
      await motor.setAudioContext(_contexto);
      await motor.setReleaseMode(ReleaseMode.loop);
      if (generacion != _generacionMotor) return;
      await motor.play(
        AssetSource('Motor.mp3'),
        volume: volumen,
        mode: PlayerMode.lowLatency,
      );
      if (generacion != _generacionMotor) return;
      _motor = motor;
      _tasaMotor = 1;
      if (_motorPausado) pausarMotor();
    } catch (e) {
      debugPrint('Motor sin sonido: $e');
    } finally {
      if (!identical(_motor, motor)) await _liberar(motor);
    }
  }

  /// Ajusta el tono del motor según la velocidad (0..1).
  static void tonoMotor(double v) {
    final tasa = (0.75 + v * 0.9).clamp(0.5, 2.0);
    if ((tasa - _tasaMotor).abs() < 0.04 || _motor == null) return;
    _tasaMotor = tasa;
    _motor!.setPlaybackRate(tasa).catchError((_) {});
  }

  static void pausarMotor() {
    _motorPausado = true;
    _motor?.pause().catchError((_) {});
  }

  static void reanudarMotor() {
    _motorPausado = false;
    _motor?.resume().catchError((_) {});
  }

  static Future<void> detenerMotor() async {
    _generacionMotor++;
    _motorPausado = false;
    final m = _motor;
    _motor = null;
    if (m != null) await _liberar(m);
  }

  static Future<void> _liberar(AudioPlayer reproductor) async {
    try {
      await reproductor.dispose();
    } catch (e) {
      debugPrint('No se pudo liberar el reproductor: $e');
    }
  }

  static void vibrar({bool fuerte = false}) {
    if (!Progreso.i.vibracion || kIsWeb) return;
    fuerte ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
  }
}
