import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class CochesTrafico {
  List<Map<String, dynamic>> coches = [];
  List<Rect> hitboxes = []; // Lista de hitboxes
  Random random = Random();
  int spawnInterval = 4000;
  int cochesPorSpawn = 1;
  int timeElapsed = 0;
  late Timer spawnTimer;
  Timer? movementTimer; // Ahora opcional para evitar errores de inicialización

  void setHitbox(Rect rect) {
    hitboxes.add(rect);
  }

  void actualizarMovimientoCoches() {
    hitboxes.clear(); // Limpiar hitboxes antes de regenerarlas

    for (int i = coches.length - 1; i >= 0; i--) {
      coches[i]["y"] = (coches[i]["y"] ?? -100) + 3; // Mueve el coche hacia abajo

      if (coches[i]["y"] > 700) { // Elimina coches fuera de pantalla
        coches.removeAt(i);
      } else {
        _actualizarHitbox(coches[i]); // Hitbox dinámico
      }
    }
  }

  void iniciarTrafico(Function actualizarEstado, BuildContext context) {
    spawnTimer = Timer.periodic(Duration(milliseconds: spawnInterval), (timer) {
      actualizarEstado(() {
        final safeArea = MediaQuery.of(context).padding;
        final screenWidth = MediaQuery.of(context).size.width - safeArea.left - safeArea.right;
        final margenLateral = screenWidth * 0.10;
        final zonaTraficoAncho = screenWidth * 0.60;
        final numCarriles = 3;

        for (int i = 0; i < cochesPorSpawn; i++) {
          int indiceCarril = random.nextInt(numCarriles);
          double posX = margenLateral + (indiceCarril * (zonaTraficoAncho / numCarriles)) 
                      - (zonaTraficoAncho / numCarriles / 2) 
                      + (screenWidth * 0.01);

          // Selecciona aleatoriamente una imagen
          String imagen = "assets/images/trafico/trafico${random.nextInt(11) + 1}.svg";

          // Mantiene el ancho fijo pero ajusta la altura automáticamente
          double ancho = screenWidth * 0.15 * 0.9; // Reduce el ancho un 10%
          double alto = ancho * 1.2 * 0.9; // Reduce la altura un 10%, manteniendo la proporción

          coches.add({"x": posX, "y": -100.0, "imagen": imagen, "ancho": ancho, "alto": alto});
        }
      });
    });

    // Aseguramos que movementTimer se inicializa correctamente
    movementTimer = Timer.periodic(Duration(milliseconds: 80), (timer) {
      actualizarEstado(() {
        actualizarMovimientoCoches();
      });
    });
  }

  void _actualizarHitbox(Map<String, dynamic> coche) {
    final anchoCoche = coche["ancho"] ?? (coche["imagen"] != null ? 80.0 : 60.0);
    final altoCoche = coche["alto"] ?? (coche["imagen"] != null ? 120.0 : 100.0);

    final hitbox = Rect.fromLTWH(coche["x"], coche["y"], anchoCoche, altoCoche);
    hitboxes.add(hitbox);
  }

  void drawHitboxes(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    for (final rect in hitboxes) {
      canvas.drawRect(rect, paint);
    }
  }

  // Método `dispose()` corregido para evitar el error de `LateInitializationError`
  void dispose() {
    spawnTimer.cancel();
    movementTimer?.cancel(); // Se usa `?.cancel()` para evitar errores si `movementTimer` no fue inicializado
  }
}