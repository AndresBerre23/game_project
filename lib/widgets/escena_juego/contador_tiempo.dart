import 'dart:async';
import 'package:flutter/material.dart';

class ContadorTiempo extends StatefulWidget {
  const ContadorTiempo({
    super.key,
    required this.juegoIniciado,
    required this.pausado,        // ← NUEVO
  });

  final bool juegoIniciado;
  final bool pausado;             // ← NUEVO

  @override
  _ContadorTiempoState createState() => _ContadorTiempoState();
}

class _ContadorTiempoState extends State<ContadorTiempo> {
  int  _segundos = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.juegoIniciado && !widget.pausado) _arrancar();
  }

  @override
  void didUpdateWidget(covariant ContadorTiempo old) {
    super.didUpdateWidget(old);

    // ① El juego acaba de arrancar → iniciar
    if (widget.juegoIniciado && !old.juegoIniciado) {
      _segundos = 0;
      _arrancar();
    }

    // ② Pasa de activo a pausado → detener
    if (widget.pausado && !old.pausado) {
      _timer?.cancel();
    }
  }

  void _arrancar() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!widget.pausado) {
        setState(() => _segundos++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt() {
    final m = _segundos ~/ 60;
    final s = (_segundos % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).primaryColor;
    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 20),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color, width: 2),
            ),
            child: Text(
              widget.juegoIniciado ? _fmt() : '00:00',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}