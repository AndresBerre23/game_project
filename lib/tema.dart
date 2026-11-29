import 'package:flutter/material.dart';

/// Paleta y tema neón de NiTRON.
class Neon {
  static const cian = Color(0xFF2BE8FF);
  static const magenta = Color(0xFFFF2BD6);
  static const morado = Color(0xFF7A3CFF);
  static const verde = Color(0xFF39FF88);
  static const amarillo = Color(0xFFFFCF3D);
  static const rojo = Color(0xFFFF2A3A);
  static const naranja = Color(0xFFFF8A3D);
  static const fondo = Color(0xFF0B0620);
  static const panel = Color(0xFF160E33);
  static const borde = Color(0xFF3B2A6E);
  static const textoSuave = Color(0xFFB9A8E6);

  static const degradado = LinearGradient(colors: [cian, magenta]);
}

final ThemeData temaNitron = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: Neon.fondo,
  colorScheme: const ColorScheme.dark(
    primary: Neon.cian,
    secondary: Neon.magenta,
    surface: Neon.panel,
  ),
  primaryColor: Neon.cian,
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1.2),
    titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
    bodyMedium: TextStyle(fontSize: 15, color: Colors.white),
    bodySmall: TextStyle(fontSize: 12.5, color: Neon.textoSuave),
  ),
  sliderTheme: const SliderThemeData(activeTrackColor: Neon.cian, thumbColor: Neon.cian, inactiveTrackColor: Neon.borde),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Neon.cian : Colors.grey),
    trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Neon.cian.withValues(alpha: .35) : Neon.borde),
  ),
  snackBarTheme: const SnackBarThemeData(backgroundColor: Neon.panel, contentTextStyle: TextStyle(color: Colors.white)),
);
