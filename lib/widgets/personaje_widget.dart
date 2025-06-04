import 'package:flutter/material.dart';

class PersonajeWidget extends StatelessWidget {
  const PersonajeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Center(
        child: Text(
          '🏃',
          style: TextStyle(fontSize: 32),
        ),
      ),
    );
  }
}