import 'package:shared_preferences/shared_preferences.dart';

class Usuario {
  static int _monedasAcumuladas = 0;
  static List<String> _cochesComprados = ["assets/images/coches/predeterminado.png"]; // 🔹 Incluye un coche inicial desbloqueado

  // Cargar datos del usuario desde almacenamiento local
  static Future<void> cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    _monedasAcumuladas = prefs.getInt('monedas_acumuladas') ?? 0;
    _cochesComprados = prefs.getStringList('coches_comprados') ?? _cochesComprados;
  }

  static int get monedasAcumuladas => _monedasAcumuladas;
  static List<String> get cochesComprados => _cochesComprados;

  // Sumar monedas obtenidas en el juego
  static Future<void> sumarMonedas(int cantidad) async {
    _monedasAcumuladas += cantidad;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('monedas_acumuladas', _monedasAcumuladas);
  }

  // Comprar un coche y guardarlo en la lista
  static Future<bool> comprarCoche(String coche, int precio) async {
    if (_monedasAcumuladas >= precio) {
      _monedasAcumuladas -= precio;
      _cochesComprados.add(coche);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('monedas_acumuladas', _monedasAcumuladas);
      await prefs.setStringList('coches_comprados', _cochesComprados);

      return true;
    }
    return false;
  }

  // Verificar si un coche ya está comprado
  static bool cocheComprado(String coche) {
    return _cochesComprados.contains(coche);
  }
}