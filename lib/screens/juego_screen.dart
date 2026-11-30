import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../data/gira_neon.dart';
import '../data/misiones.dart';
import '../data/progreso.dart';
import '../game/entidades.dart';
import '../game/nitron_game.dart';
import '../main.dart';
import '../servicios/audio.dart';
import '../tema.dart';
import '../widgets/neon.dart';
import 'garaje_screen.dart';

class JuegoScreen extends StatefulWidget {
  const JuegoScreen({super.key, required this.modo}) : etapa = null;
  const JuegoScreen.gira({super.key, required GiraEtapa etapa})
      : etapa = etapa,
        modo = etapa == GiraEtapa.atardecer
            ? ModoJuego.dobleSentido
            : ModoJuego.infinito;

  final ModoJuego modo;
  final GiraEtapa? etapa;

  @override
  State<JuegoScreen> createState() => _JuegoScreenState();
}

class _JuegoScreenState extends State<JuegoScreen> with WidgetsBindingObserver {
  late NitronGame game;
  bool pausado = false;
  bool tutorial = !Progreso.i.tutorialVisto;
  ResultadoPartida? fin;
  bool nuevoRecord = false;
  bool nuevaEstela = false;
  final Map<int, double> _dedos = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _nuevaPartida();
  }

  void _nuevaPartida() {
    final p = Progreso.i;
    game = NitronGame(
      coche: p.coche,
      estilo: p.estiloDe(p.coche.id),
      modo: widget.modo,
      etapa: widget.etapa,
      control: p.control,
      sensibilidad: p.sensibilidad,
      onFin: _alTerminar,
    );
    if (tutorial) game.pauseEngine();
    Audio.musica('corriendo.mp3');
  }

  void _alTerminar(ResultadoPartida r) {
    final gira = game.resultadoGira;
    if (gira == null) {
      nuevoRecord = Progreso.i.registrarPartida(r);
    } else {
      nuevaEstela = Progreso.i.registrarGira(gira, monedasGanadas: r.monedas);
      Audio.efecto('selected.mp3');
    }
    Audio.detenerMotor();
    if (mounted) setState(() => fin = r);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      if (fin == null && !pausado && !tutorial) _pausar();
      Audio.pausarMusica();
    } else {
      Audio.reanudarMusica();
      if (pausado || tutorial) Audio.pausarMotor();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Audio.detenerMotor();
    super.dispose();
  }

  void _pausar() {
    if (fin != null) return;
    game.pausar();
    setState(() => pausado = true);
  }

  void _reanudar() {
    game.reanudar();
    setState(() => pausado = false);
  }

  void _reintentar() {
    Audio.efecto('selected.mp3');
    Audio.detenerMotor();
    setState(() {
      fin = null;
      pausado = false;
      nuevaEstela = false;
      _nuevaPartida();
    });
  }

  Future<void> _salir() async {
    Audio.detenerMotor();
    Navigator.of(context).pop();
  }

  void _siguienteEtapa(GiraEtapa etapa) {
    Audio.efecto('next.mp3');
    Navigator.of(context).pushReplacement(
      rutaFundido(JuegoScreen.gira(etapa: etapa)),
    );
  }

  // Control táctil: mitad izquierda / derecha de la pantalla.
  void _actualizarTactil() {
    if (Progreso.i.control != TipoControl.tactil && _dedos.isEmpty) return;
    final w = MediaQuery.of(context).size.width;
    double s = 0;
    for (final x in _dedos.values) {
      s += x < w / 2 ? -1 : 1;
    }
    game.steerTactil = s.clamp(-1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final gira = game.resultadoGira;
    return PopScope(
      canPop: fin != null && gira != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && fin == null && !tutorial) pausado ? _reanudar() : _pausar();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(children: [
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (Progreso.i.control == TipoControl.tactil) {
                  _dedos[e.pointer] = e.localPosition.dx;
                  _actualizarTactil();
                }
              },
              onPointerMove: (e) {
                if (_dedos.containsKey(e.pointer)) {
                  _dedos[e.pointer] = e.localPosition.dx;
                  _actualizarTactil();
                }
              },
              onPointerUp: (e) {
                _dedos.remove(e.pointer);
                _actualizarTactil();
                if (_dedos.isEmpty) game.steerTactil = 0;
              },
              onPointerCancel: (e) {
                _dedos.remove(e.pointer);
                game.steerTactil = 0;
              },
              child: GameWidget(key: ObjectKey(game), game: game, autofocus: true),
            ),
          ),
          if (fin == null) Positioned.fill(child: _Hud(game: game, onPausa: _pausar)),
          if (pausado) Positioned.fill(child: _Pausa(onSeguir: _reanudar, onReintentar: _reintentar, onSalir: _salir, onRecalibrar: game.recalibrar)),
          if (tutorial)
            Positioned.fill(
              child: _Tutorial(onListo: () {
                Progreso.i.tutorialVisto = true;
                Progreso.i.guardar();
                game.recalibrar();
                game.resumeEngine();
                setState(() => tutorial = false);
              }),
            ),
          if (fin != null)
            Positioned.fill(
              child: gira == null
                  ? _Fin(r: fin!, nuevoRecord: nuevoRecord, onReintentar: _reintentar, onSalir: _salir)
                  : _FinGira(
                      resultado: gira,
                      monedas: fin!.monedas,
                      nuevaEstela: nuevaEstela,
                      onReintentar: _reintentar,
                      onSiguiente: _siguienteEtapa,
                      onSalir: _salir,
                    ),
            ),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ HUD
class _Hud extends StatelessWidget {
  const _Hud({required this.game, required this.onPausa});
  final NitronGame game;
  final VoidCallback onPausa;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<HudDatos>(
        valueListenable: game.hud,
        builder: (context, d, _) {
          final etapa = game.etapa;
          final gira = d.gira;
          return Stack(children: [
            // Información (no recibe toques para no estorbar al control táctil)
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Column(children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(width: 54),
                    Expanded(
                      child: Column(children: [
                        NeonText(
                          etapa == null ? '${d.puntos}' : '${gira?.restante ?? etapa.distancia} m',
                          tamano: 30,
                          brillo: etapa == null ? Neon.cian : const Color(estelaGiraNeon),
                        ),
                        Text(
                          etapa == null
                              ? '${(d.metros / 1000).toStringAsFixed(2)} km · récord ${Progreso.i.record(game.modo)}'
                              : 'Hasta la meta · ${etapa.titulo}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11.5, color: Neon.textoSuave, fontWeight: FontWeight.w600),
                        ),
                      ]),
                    ),
                    SizedBox(
                      width: 70,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        NeonText(d.kmh.round().toString(), tamano: 26, brillo: Neon.magenta),
                        const Text('km/h', style: TextStyle(fontSize: 11, color: Neon.textoSuave)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  if (gira != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: LinearProgressIndicator(
                        value: gira.progreso,
                        color: const Color(estelaGiraNeon),
                        backgroundColor: Colors.white12,
                        borderRadius: BorderRadius.circular(4),
                        minHeight: 4,
                        semanticsLabel: 'Progreso hacia la meta',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _objetivoGira(gira.objetivo1, gira.logrado1),
                        _objetivoGira(gira.objetivo2, gira.logrado2),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  Row(children: [
                    Image.asset('assets/images/moneda.webp', width: 20),
                    const SizedBox(width: 4),
                    Text('${d.monedas}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    if (d.combo > 1) _chip('COMBO ×${d.combo}', Neon.magenta, d.comboT / 4),
                    const Spacer(),
                    if (d.tiempo >= 0) NeonText('${d.tiempo.ceil()}s', tamano: 24, brillo: d.tiempo < 10 ? Neon.rojo : Neon.verde),
                  ]),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    if (d.escudo) _poder('ESCUDO', Neon.cian, null),
                    if (d.iman > 0) _poder('IMÁN', Neon.magenta, d.iman / 10),
                    if (d.x2 > 0) _poder('×2', Neon.amarillo, d.x2 / 10),
                    if (d.contrario) _poder('CONTRARIO ×2', Neon.naranja, null),
                  ]),
                ]),
              ),
            ),
            // Botón de pausa
            Positioned(
              left: 12,
              top: 8,
              child: GestureDetector(
                onTap: onPausa,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(13), border: Border.all(color: Neon.cian.withValues(alpha: .7))),
                  child: const Icon(Icons.pause_rounded, color: Colors.white),
                ),
              ),
            ),
            // Nitro
            Positioned(
              left: 18,
              right: 18,
              bottom: 14,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: IgnorePointer(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(d.nitroActivo ? '¡NITRO!' : 'NITRO', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Neon.textoSuave)),
                      const SizedBox(height: 4),
                      Container(
                        height: 12,
                        decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(6)),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: d.nitro.clamp(0, 1),
                          child: Container(decoration: BoxDecoration(gradient: Neon.degradado, borderRadius: BorderRadius.circular(6), boxShadow: [BoxShadow(color: Neon.magenta.withValues(alpha: .7), blurRadius: 10)])),
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTapDown: (_) => game.activarNitro(),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: d.nitro >= .3 || d.nitroActivo ? 1 : .4,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: .5),
                        border: Border.all(color: d.nitroActivo ? Neon.cian : Neon.magenta, width: 3),
                        boxShadow: [BoxShadow(color: (d.nitroActivo ? Neon.cian : Neon.magenta).withValues(alpha: .6), blurRadius: 16)],
                      ),
                      alignment: Alignment.center,
                      child: const Text('N₂O', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                    ),
                  ),
                ),
              ]),
            ),
          ]);
        },
      ),
    );
  }

  Widget _objetivoGira(String texto, bool logrado) {
    final color = logrado ? const Color(estelaGiraNeon) : Neon.textoSuave;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xDD160E33),
        border: Border.all(color: logrado ? color : Neon.borde),
        borderRadius: BorderRadius.circular(9),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(logrado ? Icons.star_rounded : Icons.star_border_rounded, color: color, size: 14),
          const SizedBox(width: 4),
          Flexible(
            child: Text(texto, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _chip(String t, Color c, double progreso) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: c.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c),
          boxShadow: [BoxShadow(color: c.withValues(alpha: .5 * progreso.clamp(0, 1)), blurRadius: 12)],
        ),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
      );

  Widget _poder(String t, Color c, double? resto) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(10), border: Border.all(color: c)),
        child: Text(resto == null ? t : '$t ${(resto * 10).ceil()}s', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: c)),
      );
}

// ------------------------------------------------------------------ Pausa
class _Pausa extends StatelessWidget {
  const _Pausa({required this.onSeguir, required this.onReintentar, required this.onSalir, required this.onRecalibrar});
  final VoidCallback onSeguir, onReintentar, onSalir, onRecalibrar;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: .7),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: PanelNeon(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const NeonText('PAUSA', tamano: 34),
            const SizedBox(height: 20),
            BotonNeon(texto: 'Seguir', icono: Icons.play_arrow_rounded, ancho: 240, onTap: onSeguir),
            const SizedBox(height: 12),
            BotonNeon(texto: 'Reiniciar', icono: Icons.replay_rounded, ancho: 240, relleno: false, onTap: onReintentar),
            const SizedBox(height: 12),
            if (Progreso.i.control == TipoControl.inclinacion) ...[
              BotonNeon(
                  texto: 'Recalibrar inclinación',
                  icono: Icons.screen_rotation_alt_rounded,
                  ancho: 240,
                  relleno: false,
                  colores: const [Neon.verde, Neon.cian],
                  onTap: () {
                    onRecalibrar();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Listo: la posición actual del teléfono es "recto".')));
                  }),
              const SizedBox(height: 12),
            ],
            BotonNeon(texto: 'Salir al menú', icono: Icons.home_rounded, ancho: 240, relleno: false, colores: const [Neon.rojo, Neon.magenta], onTap: onSalir),
          ]),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Tutorial
class _Tutorial extends StatelessWidget {
  const _Tutorial({required this.onListo});
  final VoidCallback onListo;

  @override
  Widget build(BuildContext context) {
    final tactil = Progreso.i.control == TipoControl.tactil;
    Widget paso(IconData i, String titulo, String texto, Color c) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Container(width: 46, height: 46, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c, width: 2)), child: Icon(i, color: c)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                Text(texto, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ]),
        );
    return Container(
      color: Colors.black.withValues(alpha: .75),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: PanelNeon(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const NeonText('¿Cómo se juega?', tamano: 26),
            const SizedBox(height: 14),
            tactil
                ? paso(Icons.touch_app_rounded, 'Girar', 'Mantén pulsado el lado izquierdo o derecho de la pantalla.', Neon.cian)
                : paso(Icons.screen_rotation_alt_rounded, 'Girar', 'Inclina el teléfono. Sostenlo como vas a jugar: esa posición cuenta como "recto".', Neon.cian),
            paso(Icons.bolt_rounded, 'Rozones', 'Pasa muy cerca de los coches sin chocar: suman puntos, combo y nitro.', Neon.magenta),
            paso(Icons.local_fire_department_rounded, 'Nitro', 'Pulsa N₂O: más velocidad y atraviesas el tráfico.', Neon.naranja),
            paso(Icons.stars_rounded, 'Monedas y poderes', 'Recoge monedas para el garaje. Evita conos y aceite.', Neon.amarillo),
            const SizedBox(height: 16),
            BotonNeon(texto: '¡A correr!', icono: Icons.flag_rounded, onTap: onListo),
          ]),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Fin de partida
class _FinGira extends StatelessWidget {
  const _FinGira({
    required this.resultado,
    required this.monedas,
    required this.nuevaEstela,
    required this.onReintentar,
    required this.onSiguiente,
    required this.onSalir,
  });

  final ResultadoGira resultado;
  final int monedas;
  final bool nuevaEstela;
  final VoidCallback onReintentar, onSalir;
  final ValueChanged<GiraEtapa> onSiguiente;

  @override
  Widget build(BuildContext context) {
    const aurora = Color(estelaGiraNeon);
    final etapa = resultado.etapa;
    final siguiente = resultado.meta && etapa.index + 1 < GiraEtapa.values.length
        ? GiraEtapa.values[etapa.index + 1]
        : null;
    final estrellas = [resultado.meta, resultado.objetivo1, resultado.objetivo2];
    final obtenidas = estrellas.where((lograda) => lograda).length;
    final guardadas = Progreso.i.estrellasEtapa(etapa);
    final tiempo = (resultado.tiempoMs / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return Container(
      alignment: Alignment.center,
      color: const Color(0xDC09051A),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 405),
            child: PanelNeon(
              color: aurora,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(etapa.titulo, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  NeonText(
                    resultado.meta ? '¡Meta cruzada!' : 'Fin de etapa',
                    tamano: 29,
                    brillo: aurora,
                    alinear: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    label: '$obtenidas de 3 estrellas en este intento',
                    excludeSemantics: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final lograda in estrellas)
                          Icon(
                            lograda ? Icons.star_rounded : Icons.star_border_rounded,
                            size: 42,
                            color: lograda ? Neon.amarillo : Neon.textoSuave,
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '$tiempo s · $guardadas/3 estrellas en esta pista',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 15),
                  _resultadoObjetivo(etapa.objetivo1, resultado.objetivo1),
                  _resultadoObjetivo(etapa.objetivo2, resultado.objetivo2),
                  if (resultado.meta && monedas > 0) ...[
                    const SizedBox(height: 8),
                    Text('+$monedas monedas', style: const TextStyle(color: Neon.amarillo, fontWeight: FontWeight.w800)),
                  ],
                  if (nuevaEstela) ...[
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.auto_awesome_rounded, color: aurora),
                      title: const Text('Estela Aurora desbloqueada'),
                      subtitle: const Text('Equipar en el garaje'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: aurora),
                      onTap: () => Navigator.of(context).push(
                        rutaFundido(const GarajeScreen(abrirEstilo: true)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  BotonNeon(
                    texto: siguiente == null ? 'Repetir etapa' : 'Siguiente pista',
                    icono: siguiente == null ? Icons.replay_rounded : Icons.flag_rounded,
                    colores: const [Neon.morado, Color(0xFFBE245F)],
                    onTap: siguiente == null ? onReintentar : () => onSiguiente(siguiente),
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 4,
                    children: [
                      if (siguiente != null)
                        TextButton(onPressed: onReintentar, child: const Text('Repetir etapa')),
                      TextButton(onPressed: onSalir, child: const Text('Volver a Gira Neón')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultadoObjetivo(String texto, bool logrado) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            logrado ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 18,
            color: logrado ? const Color(estelaGiraNeon) : Neon.textoSuave,
            semanticLabel: logrado ? 'Objetivo logrado' : 'Objetivo pendiente',
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}

class _Fin extends StatelessWidget {
  const _Fin({required this.r, required this.nuevoRecord, required this.onReintentar, required this.onSalir});
  final ResultadoPartida r;
  final bool nuevoRecord;
  final VoidCallback onReintentar, onSalir;

  @override
  Widget build(BuildContext context) {
    Widget fila(String a, String b, {Color c = Colors.white}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [Text(a, style: Theme.of(context).textTheme.bodySmall), const Spacer(), Text(b, style: TextStyle(fontWeight: FontWeight.w800, color: c))]),
        );
    final completadas = Progreso.i.misiones.where((m) => m.completada && !m.reclamada).length;
    return Container(
      color: Colors.black.withValues(alpha: .72),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: .85, end: 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          builder: (_, s, child) => Transform.scale(scale: s, child: child),
          child: PanelNeon(
            color: nuevoRecord ? Neon.amarillo : Neon.borde,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              NeonText(nuevoRecord ? '¡NUEVO RÉCORD!' : 'FIN DE LA CARRERA', tamano: 26, brillo: nuevoRecord ? Neon.amarillo : Neon.magenta),
              const SizedBox(height: 8),
              NeonText('${r.puntos}', tamano: 48),
              const Text('puntos', style: TextStyle(color: Neon.textoSuave)),
              const SizedBox(height: 12),
              fila('Distancia', '${(r.metros / 1000).toStringAsFixed(2)} km'),
              fila('Rozones', '${r.rozones}'),
              fila('Mejor combo', '×${r.mejorCombo}'),
              fila('Nitros usados', '${r.usosNitro}'),
              fila('Monedas', '+${r.monedas}', c: Neon.amarillo),
              fila('Récord', '${Progreso.i.record(ModoJuego.values.byName(r.modo))} pts'),
              if (completadas > 0) ...[
                const SizedBox(height: 8),
                Text('🏁 $completadas misión(es) completada(s): cobra el premio en Misiones', textAlign: TextAlign.center, style: const TextStyle(color: Neon.verde, fontWeight: FontWeight.w700, fontSize: 13)),
              ],
              const SizedBox(height: 18),
              BotonNeon(texto: 'Otra vez', icono: Icons.replay_rounded, grande: true, ancho: 250, onTap: onReintentar),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                TextButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push(rutaFundido(const GarajeScreen()));
                  },
                  icon: const Icon(Icons.garage_rounded, color: Neon.cian),
                  label: const Text('Garaje', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 12),
                TextButton.icon(onPressed: onSalir, icon: const Icon(Icons.home_rounded, color: Neon.cian), label: const Text('Menú', style: TextStyle(color: Colors.white))),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
