// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:game_project/widgets/coins/contador_coins.dart';
// import 'package:game_project/widgets/style/gradiente_animado.dart';
// import 'package:game_project/widgets/style/neon_text.dart';

// class ContadorMonedas extends StatefulWidget {
//   const ContadorMonedas({super.key});

//   @override
//   State<ContadorMonedas> createState() => _ContadorMonedasState();
// }

// class _ContadorMonedasState extends State<ContadorMonedas> with SingleTickerProviderStateMixin {
//   int _monedas = 0;
//   late AnimationController _controller;

//   @override
//   void initState() {
//     super.initState();
//     _cargarMonedas();
//     _controller = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
//   }

//   Future<void> _cargarMonedas() async {
//     final valor = await CoinCounter.cargar();
//     setState(() => _monedas = valor);
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final startColor = Theme.of(context).primaryColor;
//     final endColor = Theme.of(context).colorScheme.secondary;

//     return SafeArea(
//       child: Align(
//         alignment: Alignment.topLeft,
//         child: Padding(
//           padding: const EdgeInsets.only(top: 10, left: 20),
//           child: AnimatedBuilder(
//             animation: _controller,
//             builder: (_, __) {
//               return CustomPaint(
//                 painter: _NeonBorderPainter(
//                   progress: _controller.value,
//                   startColor: startColor,
//                   endColor: endColor,
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Stack(
//                     children: [
//                       const Positioned.fill(child: GradienteAnimado()),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Image.asset('assets/images/coin.png', width: 24),
//                             const SizedBox(width: 8),
//                             NeonText(
//                               text: '$_monedas',
//                               fontSize: 24,
//                               textColor: Colors.white,
//                               glowColor: Colors.yellowAccent,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _NeonBorderPainter extends CustomPainter {
//   final double progress;
//   final Color startColor;
//   final Color endColor;

//   _NeonBorderPainter({
//     required this.progress,
//     required this.startColor,
//     required this.endColor,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..shader = SweepGradient(
//         startAngle: 0,
//         endAngle: 2 * pi,
//         colors: [startColor, endColor, startColor],
//         stops: [
//           (progress + 0.0) % 1.0,
//           (progress + 0.5) % 1.0,
//           (progress + 1.0) % 1.0,
//         ],
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 3;

//     final rRect = RRect.fromRectAndRadius(
//       Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
//       const Radius.circular(12),
//     );

//     canvas.drawRRect(rRect, paint);
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }
