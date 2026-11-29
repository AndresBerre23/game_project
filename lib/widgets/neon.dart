import 'dart:math';

import 'package:flutter/material.dart';

import '../tema.dart';

/// Texto con brillo neón.
class NeonText extends StatelessWidget {
  const NeonText(this.texto, {super.key, this.tamano = 24, this.color = Colors.white, this.brillo = Neon.cian, this.peso = FontWeight.w900, this.espaciado = 1, this.alinear});

  final String texto;
  final double tamano;
  final Color color;
  final Color brillo;
  final FontWeight peso;
  final double espaciado;
  final TextAlign? alinear;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      textAlign: alinear,
      style: TextStyle(
        fontSize: tamano,
        fontWeight: peso,
        color: color,
        letterSpacing: espaciado,
        shadows: [
          Shadow(blurRadius: tamano * .35, color: brillo),
          Shadow(blurRadius: tamano * .9, color: brillo.withValues(alpha: .7)),
        ],
      ),
    );
  }
}

/// Botón principal con degradado neón y efecto al pulsar.
class BotonNeon extends StatefulWidget {
  const BotonNeon({super.key, required this.texto, required this.onTap, this.icono, this.colores = const [Neon.cian, Neon.magenta], this.grande = false, this.relleno = true, this.ancho});

  final String texto;
  final VoidCallback? onTap;
  final IconData? icono;
  final List<Color> colores;
  final bool grande;
  final bool relleno;
  final double? ancho;

  @override
  State<BotonNeon> createState() => _BotonNeonState();
}

class _BotonNeonState extends State<BotonNeon> {
  bool _pulsado = false;

  @override
  Widget build(BuildContext context) {
    final activo = widget.onTap != null;
    final alto = widget.grande ? 62.0 : 48.0;
    final radio = BorderRadius.circular(alto / 2);
    return GestureDetector(
      onTapDown: activo ? (_) => setState(() => _pulsado = true) : null,
      onTapCancel: () => setState(() => _pulsado = false),
      onTapUp: activo
          ? (_) {
              setState(() => _pulsado = false);
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _pulsado ? .95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Opacity(
          opacity: activo ? 1 : .45,
          child: Container(
            height: alto,
            width: widget.ancho,
            padding: EdgeInsets.symmetric(horizontal: widget.grande ? 34 : 22),
            decoration: BoxDecoration(
              borderRadius: radio,
              gradient: widget.relleno ? LinearGradient(colors: widget.colores) : null,
              border: widget.relleno ? null : Border.all(color: widget.colores.first, width: 2),
              color: widget.relleno ? null : Colors.black.withValues(alpha: .25),
              boxShadow: [BoxShadow(color: widget.colores.last.withValues(alpha: .55), blurRadius: 18, spreadRadius: -2)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icono != null) ...[Icon(widget.icono, color: Colors.white, size: widget.grande ? 26 : 20), const SizedBox(width: 8)],
                Flexible(
                  child: Text(
                    widget.texto,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: widget.grande ? 21 : 16, letterSpacing: 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta oscura con borde neón suave.
class PanelNeon extends StatelessWidget {
  const PanelNeon({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = Neon.borde});

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xEE1B1238), Color(0xEE120C28)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .9)),
      ),
      child: child,
    );
  }
}

/// Chip con las monedas del jugador.
class ChipMonedas extends StatelessWidget {
  const ChipMonedas(this.monedas, {super.key});
  final int monedas;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(20), border: Border.all(color: Neon.amarillo.withValues(alpha: .6))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Image.asset('assets/images/moneda.webp', width: 22, height: 22),
        const SizedBox(width: 6),
        Text('$monedas', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      ]),
    );
  }
}

/// Barra de estadística (0..1) con segmentos.
class BarraStat extends StatelessWidget {
  const BarraStat({super.key, required this.nombre, required this.valor, this.extra = 0, this.color = Neon.cian});
  final String nombre;
  final double valor;
  final double extra;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        SizedBox(width: 96, child: Text(nombre, style: Theme.of(context).textTheme.bodySmall)),
        Expanded(
          child: LayoutBuilder(builder: (context, c) {
            return Stack(children: [
              Container(height: 9, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(5))),
              Container(height: 9, width: c.maxWidth * min(1, valor + extra), decoration: BoxDecoration(color: Neon.verde, borderRadius: BorderRadius.circular(5))),
              Container(
                height: 9,
                width: c.maxWidth * min(1, valor),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5), boxShadow: [BoxShadow(color: color.withValues(alpha: .6), blurRadius: 6)]),
              ),
            ]);
          }),
        ),
      ]),
    );
  }
}

/// Fondo animado synthwave (sol con franjas, montañas y rejilla en movimiento).
class FondoSynthwave extends StatefulWidget {
  const FondoSynthwave({super.key, this.velocidad = 1});
  final double velocidad;

  @override
  State<FondoSynthwave> createState() => _FondoSynthwaveState();
}

class _FondoSynthwaveState extends State<FondoSynthwave> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _SynthPainter(_c.value * widget.velocidad), size: Size.infinite),
      ),
    );
  }
}

class _SynthPainter extends CustomPainter {
  _SynthPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, hy = h * .52, cx = w / 2;
    final cielo = Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF07021A), Color(0xFF2A0A52), Color(0xFFA01C7A)], stops: [0, .6, 1])
          .createShader(Rect.fromLTWH(0, 0, w, hy));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, hy), cielo);
    final r = min(w, h) * .26;
    final sol = Rect.fromCircle(center: Offset(cx, hy - r * .25), radius: r);
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, w, hy));
    canvas.drawCircle(sol.center, r * 1.05, Paint()..color = const Color(0x66FF3D9A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30));
    canvas.drawCircle(sol.center, r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFE45E), Color(0xFFFF8A3D), Color(0xFFFF2B8A)]).createShader(sol));
    for (var i = 0; i < 7; i++) {
      final y = sol.center.dy + i * r * .13;
      canvas.drawRect(Rect.fromLTWH(cx - r, y, r * 2, 1.5 + i * 1.3), Paint()..color = Color.lerp(const Color(0xFF2A0A52), const Color(0xFFA01C7A), (y / hy).clamp(0, 1))!);
    }
    canvas.restore();
    final mont = Path()..moveTo(0, hy);
    final pts = [.0, .08, .16, .24, .3, .36, .64, .7, .76, .84, .92, 1.0];
    final alt = [.04, .09, .05, .11, .06, .02, .02, .07, .12, .05, .1, .04];
    for (var i = 0; i < pts.length; i++) {
      mont.lineTo(w * pts[i], hy - h * alt[i]);
    }
    mont
      ..lineTo(w, hy)
      ..close();
    canvas.drawPath(mont, Paint()..color = const Color(0xFF12042B));
    canvas.drawPath(mont, Paint()..color = Neon.magenta..style = PaintingStyle.stroke..strokeWidth = 1.4..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3));
    canvas.drawRect(Rect.fromLTWH(0, hy, w, h - hy), Paint()..color = const Color(0xFF0A0217));
    final linea = Paint()
      ..color = const Color(0xCCB026FF)
      ..strokeWidth = 1.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
    for (var i = 0; i < 14; i++) {
      final z = (i + 1 - (t % 1)) / 14;
      final y = hy + (h - hy) * pow(1 - z, 2.4) .toDouble();
      canvas.drawLine(Offset(0, y), Offset(w, y), linea);
    }
    for (var i = -12; i <= 12; i++) {
      canvas.drawLine(Offset(cx, hy), Offset(cx + i * w * .22, h), linea);
    }
  }

  @override
  bool shouldRepaint(_SynthPainter old) => old.t != t;
}

/// Encabezado de pantalla con botón atrás y título neón.
class CabeceraNeon extends StatelessWidget {
  const CabeceraNeon({super.key, required this.titulo, this.derecha});
  final String titulo;
  final Widget? derecha;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      child: Row(children: [
        IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Neon.cian), onPressed: () => Navigator.of(context).maybePop()),
        Expanded(child: NeonText(titulo, tamano: 22)),
        if (derecha != null) derecha!,
      ]),
    );
  }
}
