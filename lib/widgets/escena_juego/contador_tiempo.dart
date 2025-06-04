import 'dart:async';
import 'package:flutter/material.dart';

class ContadorTiempo extends StatefulWidget {
  const ContadorTiempo({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ContadorTiempoState createState() => _ContadorTiempoState();
}

class _ContadorTiempoState extends State<ContadorTiempo> {
  int segundosJugados = 0;
  Timer? _contadorTiempo;

  @override
  void initState() {
    super.initState();
    _contadorTiempo = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        segundosJugados++;
      });
    });
  }

  @override
  void dispose() {
    _contadorTiempo?.cancel();
    super.dispose();
  }

  String _formatoTiempo() {
    int minutos = segundosJugados ~/ 60;
    int segundos = segundosJugados % 60;
    return "$minutos:${segundos.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea( // 🔹 Evita solapamiento con el sistema
      child: Align(
        alignment: Alignment.topRight, // 🔹 Mantiene alineación a la derecha
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 20),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _formatoTiempo(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}