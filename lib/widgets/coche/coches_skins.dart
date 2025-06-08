import 'package:game_project/widgets/usuario/usuario.dart';

class CochesSkins {
  static final List<Map<String, dynamic>> coches = [
    {"imagen": 'assets/images/coches/predeterminado.png', "precio": 0},
    {"imagen": 'assets/images/coches/alto.png', "precio": 100},
    {"imagen": 'assets/images/coches/kia_sportage.png', "precio": 1500},
    {"imagen": 'assets/images/coches/mazda.png', "precio": 1500},
    {"imagen": 'assets/images/coches/ferrari.png', "precio": 3000},
    {"imagen": 'assets/images/coches/lambo.png', "precio": 3500},
    {"imagen": 'assets/images/coches/lambo_neon.png', "precio": 5000},
  ];

  // Verifica si el coche está comprado
  static bool cocheComprado(String coche) {
    return Usuario.cocheComprado(coche);
  }
}