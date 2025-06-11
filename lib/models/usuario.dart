import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Usuario {
  List<int> tiemposGuardados;
  int monedas;

  Usuario({required this.tiemposGuardados, required this.monedas});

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
  void restarMonedas(int cantidad) {
    if (monedas >= cantidad) {
      monedas -= cantidad;
      guardarDatos();
    } else {
      print("No tienes suficientes monedas");
    }
  }

  // Guardar datos en SharedPreferences
  Future<void> guardarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('tiemposGuardados', jsonEncode(tiemposGuardados));
    prefs.setInt('monedas', monedas);
  }

  // Cargar datos desde SharedPreferences
  static Future<Usuario> cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    String? tiemposString = prefs.getString('tiemposGuardados');
    List<int> tiempos = tiemposString != null
        ? List<int>.from(jsonDecode(tiemposString))
        : [];
    int monedas = prefs.getInt('monedas') ?? 0;
    return Usuario(tiemposGuardados: tiempos, monedas: monedas);
  }
}