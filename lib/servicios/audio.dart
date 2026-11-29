import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/progreso.dart';

/// Música, efectos y vibración, respetando los ajustes del jugador.
class Audio {
  static String? _musicaActual;
  static AudioPlayer? _motor;
  static double _tasaMotor = 1;

  static Future<void> precargar() async {
    try {
      await FlameAudio.audioCache.loadAll(['MusicaFondo.mp3', 'corriendo.mp3', 'Motor.mp3', 'choque.mp3', 'gameover.mp3', 'next.mp3', 'selected.mp3', 'enciende.mp3']);
    } catch (e) {
      debugPrint('Audio no disponible: $e');
    }
  }

  static Future<void> musica(String archivo) async {
    final vol = Progreso.i.volMusica;
    if (_musicaActual == archivo && FlameAudio.bgm.isPlaying) {
      FlameAudio.bgm.audioPlayer.setVolume(vol);
      return;
    }
    _musicaActual = archivo;
    try {
      await FlameAudio.bgm.stop();
      if (vol > 0) await FlameAudio.bgm.play(archivo, volume: vol);
    } catch (e) {
      debugPrint('No se pudo reproducir $archivo: $e');
    }
  }

  static void detenerMusica() {
    _musicaActual = null;
    FlameAudio.bgm.stop();
  }

  static void pausarMusica() => FlameAudio.bgm.pause();
  static void reanudarMusica() {
    if (_musicaActual != null && Progreso.i.volMusica > 0) FlameAudio.bgm.resume();
  }

  static void efecto(String archivo, {double volumen = 1}) {
    final v = Progreso.i.volEfectos * volumen;
    if (v <= 0) return;
    FlameAudio.play(archivo, volume: v).catchError((e) {
      debugPrint('Efecto $archivo falló: $e');
      return AudioPlayer();
    });
  }

  static Future<void> iniciarMotor() async {
    if (Progreso.i.volEfectos <= 0) return;
    try {
      _motor = await FlameAudio.loop('Motor.mp3', volume: Progreso.i.volEfectos * .35);
      _tasaMotor = 1;
    } catch (e) {
      debugPrint('Motor sin sonido: $e');
    }
  }

  /// Ajusta el tono del motor según la velocidad (0..1).
  static void tonoMotor(double v) {
    final tasa = (0.75 + v * 0.9).clamp(0.5, 2.0);
    if ((tasa - _tasaMotor).abs() < 0.04 || _motor == null) return;
    _tasaMotor = tasa;
    _motor!.setPlaybackRate(tasa).catchError((_) {});
  }

  static void pausarMotor() => _motor?.pause();
  static void reanudarMotor() => _motor?.resume();

  static Future<void> detenerMotor() async {
    final m = _motor;
    _motor = null;
    await m?.stop();
    await m?.dispose();
  }

  static void vibrar({bool fuerte = false}) {
    if (!Progreso.i.vibracion || kIsWeb) return;
    fuerte ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
  }
}
