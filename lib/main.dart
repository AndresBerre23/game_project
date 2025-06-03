import 'package:flutter/material.dart';
import 'package:game_project/themes/tema.dart';
import 'package:game_project/router/app_router.dart';

void main() => runApp(const MiJuegoApp());

class MiJuegoApp extends StatelessWidget {
  const MiJuegoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Correle chico',
      theme: miTema,
      initialRoute: AppRouter.splash,
      routes: AppRouter.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}