import 'package:flutter/material.dart';

import '../data/misiones.dart';
import '../data/progreso.dart';
import '../servicios/audio.dart';
import '../tema.dart';
import '../widgets/neon.dart';

class MisionesScreen extends StatelessWidget {
  const MisionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Progreso.i;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: FondoSynthwave(velocidad: .3)),
        Positioned.fill(child: Container(color: Colors.black.withValues(alpha: .5))),
        SafeArea(
          child: ListenableBuilder(
            listenable: p,
            builder: (context, _) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(padding: const EdgeInsets.only(bottom: 20), children: [
                  CabeceraNeon(titulo: 'Misiones', derecha: ChipMonedas(p.monedas)),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: PanelNeon(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          NeonText('Piloto nivel ${p.nivel}', tamano: 22),
                          const Spacer(),
                          Text('${p.xp % 600} / 600 XP', style: Theme.of(context).textTheme.bodySmall),
                        ]),
                        const SizedBox(height: 8),
                        ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: p.progresoNivel, minHeight: 10, backgroundColor: Colors.white12, color: Neon.cian)),
                        const SizedBox(height: 8),
                        Text('Las misiones se vuelven más difíciles (y dan más) al subir de nivel.', style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                  ),
                  for (final m in p.misiones) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: _Tarjeta(m)),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: PanelNeon(
                      color: Neon.amarillo,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Racha diaria', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text(p.recompensaDisponible ? 'Tienes una recompensa esperándote en el menú.' : 'Ya cobraste hoy. Racha actual: ${p.racha} día(s).', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 10),
                        Row(children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: Container(
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: i < p.racha ? Neon.amarillo : Colors.white12),
                              ),
                            ),
                        ]),
                      ]),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Total recorrido: ${(p.metrosTotales / 1000).toStringAsFixed(1)} km · ${p.partidas} partidas', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta(this.m);
  final Mision m;

  @override
  Widget build(BuildContext context) {
    final pct = (m.progreso / m.meta).clamp(0.0, 1.0);
    return PanelNeon(
      color: m.completada ? Neon.verde : Neon.borde,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.texto, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: Colors.white12, color: m.completada ? Neon.verde : Neon.magenta)),
            const SizedBox(height: 4),
            Text('${m.progreso.clamp(0, m.meta)} / ${m.meta}${m.porPartida ? ' (mejor partida)' : ''}', style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
        const SizedBox(width: 12),
        m.completada
            ? BotonNeon(
                texto: '+${m.recompensa}',
                colores: const [Neon.verde, Neon.cian],
                onTap: () {
                  Audio.efecto('selected.mp3');
                  Progreso.i.reclamarMision(m);
                },
              )
            : Column(children: [Image.asset('assets/images/moneda.webp', width: 22), Text('${m.recompensa}', style: const TextStyle(fontWeight: FontWeight.w800))]),
      ]),
    );
  }
}
