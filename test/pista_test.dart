import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_project/game/pista.dart';

void main() {
  test('la pista genera segmentos válidos por delante', () {
    final p = Pista(Random(1));
    for (var i = 0; i < 690; i++) {
      final s = p.at(i);
      expect(s.indice, i);
      expect(s.y1.isFinite && s.y2.isFinite && s.curva.isFinite, isTrue, reason: 'segmento $i');
    }
    p.asegurar(5000);
    expect(p.at(5000).indice, 5000);
  });
}
