import 'dart:async';
import 'dart:math';

class CochesTrafico {
  // Usamos Map<String, dynamic> para almacenar coordenadas (double) y la ruta de imagen (String)
  List<Map<String, dynamic>> coches = [];
  Random random = Random();
  int spawnInterval = 4000; // milisegundos
  int cochesPorSpawn = 1;
  int timeElapsed = 0;
  late Timer spawnTimer;
  late Timer movementTimer;

  void actualizarMovimientoCoches() {
    for (int i = coches.length - 1; i >= 0; i--) {
      coches[i]["y"] = (coches[i]["y"] ?? -100) + 3; // Mueve el coche hacia abajo

      if (coches[i]["y"] > 700) { // Elimina coches fuera de pantalla
        coches.removeAt(i);
      }
    }
  }

  void iniciarTrafico(Function actualizarEstado) {
    spawnTimer = Timer.periodic(Duration(milliseconds: spawnInterval), (timer) {
      actualizarEstado(() {
        for (int i = 0; i < cochesPorSpawn; i++) {
          double posX = random.nextInt(3) * 100.0 + 20;
          // Se elige una imagen aleatoria entre trafico1.svg y trafico11.svg
          String imagen = "assets/images/trafico/trafico${random.nextInt(11) + 1}.svg";
          coches.add({"x": posX, "y": -100.0, "imagen": imagen});
        }
      });

      timeElapsed += spawnInterval;

      if (timeElapsed >= 30000 && cochesPorSpawn == 1) {
        cochesPorSpawn = 2;
      }

      if (timeElapsed >= 45000 && spawnInterval > 3000) {
        spawnInterval = 3000;
        reiniciarSpawnTimer(actualizarEstado);
      }

      if (timeElapsed >= 60000 && spawnInterval > 2000) {
        spawnInterval -= 500;
        reiniciarSpawnTimer(actualizarEstado);
      }
    });

    movementTimer = Timer.periodic(Duration(milliseconds: 80), (timer) {
      actualizarEstado(() {
        for (int i = coches.length - 1; i >= 0; i--) {
          coches[i]["y"] = (coches[i]["y"] ?? -100) + 3;
          if (coches[i]["y"] > 700) {
            coches.removeAt(i);
          }
        }
      });
    });
  }

  void reiniciarSpawnTimer(Function actualizarEstado) {
    spawnTimer.cancel();
    spawnTimer =
        Timer.periodic(Duration(milliseconds: spawnInterval), (timer) {
      actualizarEstado(() {
        for (int i = 0; i < cochesPorSpawn; i++) {
          double posX = random.nextInt(3) * 100.0 + 20;
          String imagen = "assets/images/trafico/trafico${random.nextInt(11) + 1}.svg";
          coches.add({"x": posX, "y": -100.0, "imagen": imagen});
        }
      });
    });
  }

  void dispose() {
    spawnTimer.cancel();
    movementTimer.cancel();
  }
}