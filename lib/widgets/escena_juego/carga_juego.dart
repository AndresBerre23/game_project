import 'package:flutter/material.dart';

class CargaJuego extends StatelessWidget {
  const CargaJuego({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
        ),
      ),
    );
  }
}