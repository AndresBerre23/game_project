import 'package:flutter/material.dart';
import 'package:game_project/widgets/usuario/usuario.dart';

class ContadorCoins extends StatefulWidget {
  const ContadorCoins({super.key});

  @override
  _ContadorCoinsState createState() => _ContadorCoinsState();
}

class _ContadorCoinsState extends State<ContadorCoins> {
  @override
  void initState() {
    super.initState();
    Usuario.cargarDatos().then((_) {
      setState(() {}); // 🔹 Recargar el estado para mostrar las monedas actualizadas
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      left: 10,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Image.asset(
              "assets/images/coin.png",
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 5),
            Text(
              "${Usuario.monedasAcumuladas}", // 🔹 Se toma directamente de Usuario
              style: const TextStyle(
                color: Colors.yellow,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}