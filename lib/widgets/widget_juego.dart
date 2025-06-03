import 'package:flutter/material.dart';
import 'dart:async';

class GameWidget extends StatefulWidget {
  const GameWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _GameWidgetState createState() => _GameWidgetState();
}

class _GameWidgetState extends State<GameWidget> {
  int segundos = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() => segundos++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: Colors.grey[900])),
        Align(
          alignment: Alignment(0, 0.5),
          child: Container(
            width: 50,
            height: 80,
            color: Colors.blue,
            child: Center(child: Text('🏃', style: TextStyle(fontSize: 32))),
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          child: Text('Tiempo: $segundos s', style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}