import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_project/data/progreso.dart';
import 'package:game_project/servicios/audio.dart';

class _CacheDePrueba extends AudioCache {
  @override
  Future<String> loadPath(String archivo) async => '/audio/$archivo';
}

void main() {
  testWidgets(
    'los efectos se liberan al acabar y no acumulan consultas por cuadro',
    (tester) async {
      await tester.runAsync(() async {
        final messenger = tester.binding.defaultBinaryMessenger;
        final cacheAnterior = FlameAudio.audioCache;
        final volumenAnterior = Progreso.i.volEfectos;
        FlameAudio.audioCache = _CacheDePrueba();
        Progreso.i.volEfectos = 1;
        addTearDown(() {
          FlameAudio.audioCache = cacheAnterior;
          Progreso.i.volEfectos = volumenAnterior;
        });

        final activos = <String>{};
        final reproducidos = <String>{};
        var esperados = 12;
        var inicio = Completer<void>();
        var cierre = Completer<void>();
        var consultas = 0;
        String canal(String id) => 'xyz.luan/audioplayers/events/$id';
        Future<void> enviar(String id, Map<String, Object> evento) async {
          await messenger.handlePlatformMessage(
            canal(id),
            const StandardMethodCodec().encodeSuccessEnvelope(evento),
            null,
          );
        }

        messenger.setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers.global'),
          (_) async => null,
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers.global/events'),
          (_) async => null,
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers'),
          (llamada) async {
            final id = llamada.arguments['playerId'] as String;
            switch (llamada.method) {
              case 'create':
                activos.add(id);
                messenger.setMockMethodCallHandler(
                  MethodChannel(canal(id)),
                  (_) async => null,
                );
              case 'setSourceUrl':
                unawaited(
                  enviar(id, {'event': 'audio.onPrepared', 'value': true}),
                );
              case 'resume':
                reproducidos.add(id);
                if (reproducidos.length == esperados && !inicio.isCompleted) {
                  inicio.complete();
                }
              case 'getCurrentPosition':
                consultas++;
              case 'dispose':
                activos.remove(id);
                if (activos.isEmpty && !cierre.isCompleted) cierre.complete();
            }
            return null;
          },
        );

        for (var i = 0; i < 24; i++) {
          Audio.efecto('next.mp3');
        }
        await inicio.future.timeout(const Duration(seconds: 2));
        expect(activos, hasLength(12));
        expect(reproducidos, activos);
        expect(consultas, 0);

        for (final id in activos.toList()) {
          await enviar(id, {'event': 'audio.onComplete'});
        }
        await cierre.future.timeout(const Duration(seconds: 2));
        expect(activos, isEmpty);

        esperados = 1;
        reproducidos.clear();
        inicio = Completer<void>();
        cierre = Completer<void>();
        Audio.efecto('next.mp3');
        await inicio.future.timeout(const Duration(seconds: 2));
        expect(activos, hasLength(1));
        await cierre.future.timeout(const Duration(seconds: 7));
        expect(activos, isEmpty);
        expect(consultas, 0);
      });
    },
  );
}
