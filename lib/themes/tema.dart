import 'package:flutter/material.dart';

final ThemeData miTema = ThemeData(
  brightness: Brightness.dark, // Tema oscuro total
  primaryColor: Color(0xFF00FFFF), // Azul neón brillante
  scaffoldBackgroundColor: Colors.black, // Fondo negro absoluto
  textTheme: TextTheme(
    titleLarge: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      letterSpacing: 1.5, // Efecto futurista
    ),
    bodyMedium: TextStyle(
      fontSize: 16,
      color: Colors.white,
    ),
  ),
  buttonTheme: ButtonThemeData(
    buttonColor: Colors.black,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: Color(0xFF00FFFF), width: 2), // Borde neón
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Color(0xFF00FFFF), width: 2), // Borde neón
      ),
    ),
  ),
  iconTheme: IconThemeData(
    color: Color(0xFF00FFFF), // Íconos en azul neón
    size: 28,
  ),
);