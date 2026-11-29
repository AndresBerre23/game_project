import 'package:flutter/material.dart';

import '../data/progreso.dart';
import '../servicios/audio.dart';
import '../tema.dart';
import '../widgets/neon.dart';

class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Progreso.i;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: p,
          builder: (context, _) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
                const CabeceraNeon(titulo: 'Ajustes'),
                _seccion(context, 'Sonido', [
                  _deslizador(context, 'Música', Icons.music_note_rounded, p.volMusica, (v) {
                    p.volMusica = v;
                    Audio.musica('MusicaFondo.mp3');
                  }),
                  _deslizador(context, 'Efectos', Icons.graphic_eq_rounded, p.volEfectos, (v) => p.volEfectos = v, alSoltar: () => Audio.efecto('next.mp3')),
                ]),
                _seccion(context, 'Controles', [
                  const Text('Cómo girar', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SegmentedButton<TipoControl>(
                    segments: const [
                      ButtonSegment(value: TipoControl.inclinacion, label: Text('Inclinar'), icon: Icon(Icons.screen_rotation_alt_rounded)),
                      ButtonSegment(value: TipoControl.tactil, label: Text('Tocar'), icon: Icon(Icons.touch_app_rounded)),
                    ],
                    selected: {p.control},
                    onSelectionChanged: (s) {
                      p.control = s.first;
                      p.guardar();
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    p.control == TipoControl.inclinacion
                        ? 'Se calibra solo al empezar: la posición en la que sostienes el teléfono cuenta como "recto". Puedes recalibrar desde la pausa.'
                        : 'Mantén pulsado el lado izquierdo o derecho de la pantalla.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (p.control == TipoControl.inclinacion) _deslizador(context, 'Sensibilidad', Icons.tune_rounded, (p.sensibilidad - .5) / 1.5, (v) => p.sensibilidad = .5 + v * 1.5),
                  const SizedBox(height: 4),
                  Text('En computadora: flechas o A/D para girar, espacio para el nitro.', style: Theme.of(context).textTheme.bodySmall),
                ]),
                _seccion(context, 'Otros', [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Vibración'),
                    value: p.vibracion,
                    onChanged: (v) {
                      p.vibracion = v;
                      p.guardar();
                      Audio.vibrar();
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.school_rounded, color: Neon.cian),
                    title: const Text('Ver el tutorial otra vez'),
                    onTap: () {
                      p.tutorialVisto = false;
                      p.guardar();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Se mostrará en la próxima partida.')));
                    },
                  ),
                ]),
                const SizedBox(height: 10),
                const Center(child: Text('NiTRON · hecho con Flutter y Flame', style: TextStyle(color: Neon.textoSuave, fontSize: 12))),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _seccion(BuildContext context, String titulo, List<Widget> hijos) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: PanelNeon(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            NeonText(titulo, tamano: 18, brillo: Neon.magenta),
            const SizedBox(height: 10),
            ...hijos,
          ]),
        ),
      );

  Widget _deslizador(BuildContext context, String nombre, IconData i, double valor, void Function(double) cambiar, {VoidCallback? alSoltar}) {
    return Row(children: [
      Icon(i, color: Neon.cian, size: 22),
      const SizedBox(width: 10),
      SizedBox(width: 92, child: Text(nombre)),
      Expanded(
        child: Slider(
          value: valor.clamp(0, 1),
          onChanged: (v) {
            cambiar(v);
            Progreso.i.guardar();
          },
          onChangeEnd: (_) => alSoltar?.call(),
        ),
      ),
    ]);
  }
}
