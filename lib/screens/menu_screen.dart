import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/catalogo.dart';
import '../data/gira_neon.dart';
import '../data/misiones.dart';
import '../data/progreso.dart';
import '../main.dart';
import '../servicios/audio.dart';
import '../tema.dart';
import '../widgets/neon.dart';
import 'ajustes_screen.dart';
import 'garaje_screen.dart';
import 'gira_neon_screen.dart';
import 'juego_screen.dart';
import 'misiones_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final p = Progreso.i;

  @override
  void initState() {
    super.initState();
    Audio.musica('MusicaFondo.mp3');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (p.recompensaDisponible && mounted) _mostrarRecompensa();
    });
  }

  Future<void> _mostrarRecompensa() async {
    final dia = p.diaRacha;
    await showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: PanelNeon(
          color: Neon.amarillo,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const NeonText('Recompensa diaria', tamano: 24, brillo: Neon.amarillo),
            const SizedBox(height: 6),
            Text('Día $dia de 7 · vuelve mañana para más', style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 16),
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
              for (var i = 0; i < 7; i++)
                Container(
                  width: 58,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: i + 1 == dia ? Neon.amarillo.withValues(alpha: .2) : Colors.white.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: i + 1 == dia ? Neon.amarillo : (i + 1 < dia ? Neon.verde : Neon.borde)),
                  ),
                  child: Column(children: [
                    Text('Día ${i + 1}', style: const TextStyle(fontSize: 11, color: Neon.textoSuave)),
                    const SizedBox(height: 4),
                    Text('${recompensasDiarias[i]}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ]),
                ),
            ]),
            const SizedBox(height: 18),
            BotonNeon(
              texto: 'Cobrar ${recompensasDiarias[dia - 1]}',
              colores: const [Neon.amarillo, Neon.naranja],
              onTap: () {
                p.cobrarRecompensa();
                Audio.efecto('selected.mp3');
                Navigator.pop(ctx);
              },
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _ir(Widget w) async {
    Audio.efecto('next.mp3', volumen: .6);
    await Navigator.of(context).push(rutaFundido(w));
    if (mounted) {
      Audio.musica('MusicaFondo.mp3');
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: FondoSynthwave(velocidad: .6)),
        Positioned.fill(child: Container(color: Colors.black.withValues(alpha: .25))),
        SafeArea(
          child: ListenableBuilder(
            listenable: p,
            builder: (context, _) => LayoutBuilder(builder: (context, c) {
              final compacto = c.maxHeight < 755;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: c.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(padding: const EdgeInsets.only(top: 8), child: _barraSuperior()),
                          Column(children: [
                            const SizedBox(height: 8),
                            Image.asset('assets/images/logo.webp', height: compacto ? 84 : 124),
                            NeonText('NiTRON', tamano: compacto ? 41 : 48, espaciado: 6, brillo: Neon.magenta),
                          ]),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: _cochePreview(compacto ? 104 : 142),
                          ),
                          Column(children: [
                            _entradaGira(),
                            const SizedBox(height: 12),
                            _selectorModo(),
                            const SizedBox(height: 12),
                            BotonNeon(texto: 'JUGAR', icono: Icons.play_arrow_rounded, grande: true, ancho: 260, onTap: () => _ir(JuegoScreen(modo: p.modo))),
                          ]),
                          Padding(
                            padding: EdgeInsets.only(top: 12, bottom: compacto ? 8 : 20),
                            child: Wrap(alignment: WrapAlignment.center, runSpacing: 8, children: [
                              _botonIcono(Icons.garage_rounded, 'Garaje', () => _ir(const GarajeScreen())),
                              _botonIcono(Icons.flag_rounded, 'Misiones', () => _ir(const MisionesScreen()), aviso: p.misiones.any((m) => m.completada && !m.reclamada)),
                              _botonIcono(Icons.tune_rounded, 'Ajustes', () => _ir(const AjustesScreen())),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ]),
    );
  }

  Widget _entradaGira() {
    const aurora = Color(estelaGiraNeon);
    return Material(
      color: const Color(0xEC142A36),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: aurora),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _ir(const GiraNeonScreen()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.route_rounded, color: aurora, size: 29),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Gira Neón', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                    Text(
                      p.estrellasGira == 0 ? 'Campaña · 3 pistas' : '${p.estrellasGira}/9 estrellas',
                      style: const TextStyle(fontSize: 11.5, color: aurora),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: aurora),
            ],
          ),
        ),
      ),
    );
  }

  Widget _barraSuperior() {
    return Row(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(20), border: Border.all(color: Neon.cian.withValues(alpha: .6))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Nivel ${p.nivel}', style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: p.progresoNivel, minHeight: 6, backgroundColor: Colors.white12, color: Neon.cian)),
          ),
        ]),
      ),
      const Spacer(),
      ChipMonedas(p.monedas),
    ]);
  }

  Widget _cochePreview(double alto) {
    final c = p.coche;
    final estilo = p.estiloDe(c.id);
    final img = c.archivo != null && !kIsWeb ? Image.file(File(c.archivo!), height: alto) : Image.asset('assets/images/${c.asset}', height: alto);
    return GestureDetector(
      onTap: () => _ir(const GarajeScreen()),
      child: Column(children: [
        Stack(alignment: Alignment.bottomCenter, children: [
          if (estilo.underglow != 0)
            Container(
              width: alto * 1.4,
              height: alto * .2,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(alto), boxShadow: [BoxShadow(color: Color(estilo.underglow).withValues(alpha: .9), blurRadius: 24, spreadRadius: 4)]),
            ),
          img,
        ]),
        const SizedBox(height: 6),
        Text(c.nombre, style: const TextStyle(fontWeight: FontWeight.w700, color: Neon.textoSuave)),
      ]),
    );
  }

  Widget _selectorModo() {
    return PanelNeon(
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        Row(children: [
          for (final m in ModoJuego.values)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Audio.efecto('next.mp3', volumen: .5);
                  p.modo = m;
                  p.guardar();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: p.modo == m ? Neon.cian.withValues(alpha: .18) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.modo == m ? Neon.cian : Colors.white24),
                  ),
                  child: Text(m.nombre, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: p.modo == m ? Colors.white : Neon.textoSuave)),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 8),
        Text(p.modo.descripcion, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text('Récord: ${p.record(p.modo)} pts', style: const TextStyle(fontWeight: FontWeight.w700, color: Neon.amarillo, fontSize: 13)),
      ]),
    );
  }

  Widget _botonIcono(IconData i, String t, VoidCallback onTap, {bool aviso = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Column(children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Neon.magenta.withValues(alpha: .7)),
                boxShadow: [BoxShadow(color: Neon.magenta.withValues(alpha: .3), blurRadius: 12)],
              ),
              child: Icon(i, color: Colors.white, size: 28),
            ),
            if (aviso)
              Positioned(right: -3, top: -3, child: Container(width: 14, height: 14, decoration: const BoxDecoration(color: Neon.verde, shape: BoxShape.circle))),
          ]),
          const SizedBox(height: 4),
          Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

/// Precio con formato corto.
String formatoMonedas(int m) => m >= 1000 ? '${(m / 1000).toStringAsFixed(m % 1000 == 0 ? 0 : 1)}k' : '$m';

/// Nombre bonito de un coche por id (usado en varias pantallas).
String nombreCoche(String id) => Progreso.i.todosLosCoches.firstWhere((c) => c.id == id, orElse: () => catalogoCoches.first).nombre;
