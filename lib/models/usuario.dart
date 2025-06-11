import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Usuario {
  List<int> tiemposGuardados;
  int monedas;
  List<String> cochesComprados;

  Usuario({
    required this.tiemposGuardados,
    required this.monedas,
    required this.cochesComprados,
  });

  // Método para agregar un nuevo tiempo
  void agregarTiempo(int tiempo) {
    tiemposGuardados.add(tiempo);
    guardarDatos();
  }

  // Método para sumar monedas
  void sumarMonedas(int cantidad) {
    monedas += cantidad;
    guardarDatos();
  }

  // Método para restar monedas
  bool restarMonedas(int cantidad) {
    if (monedas >= cantidad) {
      monedas -= cantidad;
      guardarDatos();
      return true;
    } else {
      print("No tienes suficientes monedas");
      return false;
    }
  }

  // Método para comprar coche
  bool comprarCoche(String cocheImagen, int precio) {
    if (!cochesComprados.contains(cocheImagen)) {
      if (restarMonedas(precio)) {
        cochesComprados.add(cocheImagen);
        guardarDatos();
        return true;
      }
    }
    return false;
  }

  // Verificar si un coche está comprado
  bool cocheComprado(String cocheImagen) {
    return cochesComprados.contains(cocheImagen);
  }

  // Guardar datos en SharedPreferences
  Future<void> guardarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('tiemposGuardados', jsonEncode(tiemposGuardados));
    prefs.setInt('monedas', monedas);
    prefs.setStringList('cochesComprados', cochesComprados);
  }

  // Cargar datos desde SharedPreferences
  static Future<Usuario> cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    String? tiemposString = prefs.getString('tiemposGuardados');
    List<int> tiempos = tiemposString != null
        ? List<int>.from(jsonDecode(tiemposString))
        : [];
    int monedas = prefs.getInt('monedas') ?? 0;
    List<String> cochesComprados = prefs.getStringList('cochesComprados') ?? [];

    return Usuario(
      tiemposGuardados: tiempos,
      monedas: monedas,
      cochesComprados: cochesComprados,
    );
  }
}
