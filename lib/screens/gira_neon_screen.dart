import 'package:flutter/material.dart';

import '../data/gira_neon.dart';
import '../data/progreso.dart';
import '../main.dart';
import '../servicios/audio.dart';
import '../tema.dart';
import '../widgets/neon.dart';
import 'garaje_screen.dart';
import 'juego_screen.dart';

const _aurora = Color(estelaGiraNeon);

Color _colorDe(GiraEtapa etapa) => switch (etapa) {
  GiraEtapa.ciudad => Neon.magenta,
  GiraEtapa.tunel => Neon.cian,
  GiraEtapa.atardecer => Neon.naranja,
};

IconData _iconoDe(GiraEtapa etapa) => switch (etapa) {
  GiraEtapa.ciudad => Icons.location_city_rounded,
  GiraEtapa.tunel => Icons.filter_center_focus_rounded,
  GiraEtapa.atardecer => Icons.wb_twilight_rounded,
};

class GiraNeonScreen extends StatelessWidget {
  const GiraNeonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progreso = Progreso.i;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF180A30), Color(0xFF090616)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 590),
              child: ListenableBuilder(
                listenable: progreso,
                builder: (context, _) {
                  final etapas = GiraEtapa.values;
                  final metas = etapas
                      .where((etapa) => progreso.estrellasEtapa(etapa) > 0)
                      .length;
                  final proxima = etapas
                      .where((etapa) => progreso.estrellasEtapa(etapa) == 0)
                      .firstOrNull;
                  return Column(
                    children: [
                      CabeceraNeon(
                        titulo: 'Gira Neón',
                        derecha: _ContadorEstrellas(
                          total: progreso.estrellasGira,
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: _MapaGira(proxima, metas),
                                  child: const SizedBox(height: 144),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              progreso.giraCompletada
                                  ? 'Gira completada'
                                  : '$metas de ${etapas.length} metas completadas',
                              style: const TextStyle(
                                color: Neon.textoSuave,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            for (final etapa in etapas)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: _TarjetaEtapa(
                                  etapa: etapa,
                                  activa: etapa == proxima,
                                  estrellas: progreso.estrellasEtapa(etapa),
                                  logrado1: progreso.objetivoGiraLogrado(
                                    etapa,
                                    1,
                                  ),
                                  logrado2: progreso.objetivoGiraLogrado(
                                    etapa,
                                    2,
                                  ),
                                  disponible: progreso.etapaDesbloqueada(etapa),
                                ),
                              ),
                            const SizedBox(height: 14),
                            _PremioAurora(equipable: progreso.giraCompletada),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContadorEstrellas extends StatelessWidget {
  const _ContadorEstrellas({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final maximo = GiraEtapa.values.length * 3;
    return Semantics(
      label: '$total de $maximo estrellas de Gira Neón',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF241534),
          border: Border.all(color: const Color(0xFF74532F)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.star_rounded, color: Neon.amarillo, size: 19),
              const SizedBox(width: 5),
              Text(
                '$total/$maximo',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaEtapa extends StatelessWidget {
  const _TarjetaEtapa({
    required this.etapa,
    required this.activa,
    required this.estrellas,
    required this.logrado1,
    required this.logrado2,
    required this.disponible,
  });

  final GiraEtapa etapa;
  final bool activa;
  final int estrellas;
  final bool logrado1;
  final bool logrado2;
  final bool disponible;

  @override
  Widget build(BuildContext context) {
    final acento = _colorDe(etapa);
    final distancia = (etapa.distancia / 1000).toStringAsFixed(1);
    final tituloAnterior = etapa.index == 0
        ? null
        : GiraEtapa.values[etapa.index - 1].titulo;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.alphaBlend(acento.withValues(alpha: .09), Neon.panel),
            const Color(0xFF120B25),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: acento.withValues(alpha: activa ? .9 : .30)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: acento.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(_iconoDe(etapa), color: acento, size: 24),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${etapa.index + 1} · ${distancia.replaceAll('.', ',')} km',
                        style: TextStyle(
                          color: acento,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        etapa.titulo,
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Semantics(
                  label: '$estrellas de 3 estrellas',
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Icon(
                          i < estrellas
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: i < estrellas
                              ? Neon.amarillo
                              : Neon.textoSuave,
                          size: 17,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              etapa.descripcion,
              style: const TextStyle(color: Neon.textoSuave, height: 1.3),
            ),
            if (disponible) ...[
              const SizedBox(height: 10),
              _Objetivo(etapa.objetivo1, logrado1),
              _Objetivo(etapa.objetivo2, logrado2),
              const SizedBox(height: 9),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: activa ? acento : const Color(0xFF261844),
                    foregroundColor: activa
                        ? const Color(0xFF170C2B)
                        : Colors.white,
                  ),
                  onPressed: () {
                    Audio.efecto('selected.mp3');
                    Navigator.of(context)
                        .push(rutaFundido(JuegoScreen.gira(etapa: etapa)));
                  },
                  icon: Icon(
                    estrellas == 0 ? Icons.flag_rounded : Icons.replay_rounded,
                    size: 19,
                  ),
                  label: Text(
                    estrellas == 0 ? 'Correr etapa' : 'Volver a correr',
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: Neon.textoSuave,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Completa $tituloAnterior para desbloquearla',
                      style: const TextStyle(
                        color: Neon.textoSuave,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Objetivo extends StatelessWidget {
  const _Objetivo(this.texto, this.logrado);

  final String texto;
  final bool logrado;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            logrado ? Icons.stars_rounded : Icons.star_border_rounded,
            color: logrado ? Neon.amarillo : Neon.textoSuave,
            size: 16,
            semanticLabel: logrado ? 'Objetivo logrado' : 'Objetivo pendiente',
          ),
          const SizedBox(width: 7),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _PremioAurora extends StatelessWidget {
  const _PremioAurora({required this.equipable});

  final bool equipable;

  @override
  Widget build(BuildContext context) {
    return PanelNeon(
      color: _aurora.withValues(alpha: .5),
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Icon(
            equipable ? Icons.auto_awesome_rounded : Icons.lock_outline_rounded,
            color: _aurora,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estela Aurora',
                  style: TextStyle(
                    color: _aurora,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (equipable)
                  TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () {
                      Audio.efecto('selected.mp3');
                      Navigator.of(context).push(
                        rutaFundido(const GarajeScreen(abrirEstilo: true)),
                      );
                    },
                    icon: const Icon(Icons.garage_rounded, size: 18),
                    label: const Text('Ir al garaje'),
                  )
                else
                  const Text(
                    'Llega a las tres metas para desbloquearla',
                    style: TextStyle(color: Neon.textoSuave, fontSize: 13),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapaGira extends CustomPainter {
  const _MapaGira(this.proxima, this.metas);

  final GiraEtapa? proxima;
  final int metas;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset p(double x, double y) => Offset(w * x, h * y);
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF0D0823), Color(0xFF2F1252), Color(0xFF501D56)],
        ).createShader(rect),
    );
    final sol = Rect.fromCircle(center: p(.78, .38), radius: size.height * .24);
    canvas.drawOval(
      sol,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFC767), Color(0xFFDE488C)],
        ).createShader(sol),
    );
    final monte = Path()..moveTo(0, size.height * .66);
    const picos = [
      (.09, .47),
      (.19, .63),
      (.28, .41),
      (.41, .63),
      (.53, .50),
      (.65, .65),
      (.76, .49),
      (.83, .61),
      (.93, .45),
      (1.0, .56),
    ];
    for (final (x, y) in picos) {
      monte.lineTo(size.width * x, size.height * y);
    }
    final bordeMontes = Paint()
      ..color = const Color(0xFFB04A8F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(monte, bordeMontes);
    monte
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(monte, Paint()..color = const Color(0xFF150D31));
    final cuadricula = Paint()
      ..color = const Color(0x557346BF)
      ..strokeWidth = .9;
    for (final y in [.68, .74, .82, .92]) {
      canvas.drawLine(p(0, y), p(1, y), cuadricula);
    }
    for (var i = -4; i <= 4; i++) {
      canvas.drawLine(p(.56 + .07 * i, .66), p(.56 + .24 * i, 1), cuadricula);
    }
    final ruta = Path()
      ..moveTo(w * .13, h * .82)
      ..cubicTo(w * .23, h * .91, w * .27, h * .58, w * .47, h * .60)
      ..cubicTo(w * .63, h * .61, w * .65, h * .76, w * .84, h * .45);
    final linea = Paint()
      ..shader = const LinearGradient(
        colors: [Neon.magenta, Neon.cian, Neon.naranja],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      ruta,
      linea
        ..strokeWidth = 7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      ruta,
      linea
        ..strokeWidth = 2
        ..maskFilter = null,
    );
    final paradas = [p(.13, .82), p(.47, .60), p(.84, .45)];
    for (final etapa in GiraEtapa.values) {
      final color = _colorDe(etapa);
      final centro = paradas[etapa.index];
      final activa = etapa == proxima;
      canvas.drawCircle(
        centro,
        activa ? 10 : 7,
        Paint()..color = const Color(0xFF180D31),
      );
      canvas.drawCircle(
        centro,
        activa ? 10 : 7,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = activa ? 2.5 : 1.5,
      );
      if (activa || etapa.index < metas) {
        canvas.drawCircle(
          centro,
          3,
          Paint()..color = activa ? Colors.white : color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_MapaGira oldDelegate) =>
      proxima != oldDelegate.proxima || metas != oldDelegate.metas;
}
