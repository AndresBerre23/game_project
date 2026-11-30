import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/catalogo.dart';
import '../data/gira_neon.dart';
import '../data/progreso.dart';
import '../main.dart';
import '../servicios/audio.dart';
import '../tema.dart';
import '../widgets/neon.dart';
import 'crear_coche_screen.dart';

class GarajeScreen extends StatefulWidget {
  const GarajeScreen({super.key, this.abrirEstilo = false});

  final bool abrirEstilo;

  @override
  State<GarajeScreen> createState() => _GarajeScreenState();
}

class _GarajeScreenState extends State<GarajeScreen> {
  final p = Progreso.i;
  late final PageController _pc;
  late int _i;
  int _pestana = 0;
  final _matricula = TextEditingController();

  List<CocheDef> get coches => p.todosLosCoches;
  CocheDef get actual => coches[_i.clamp(0, coches.length - 1)];

  @override
  void initState() {
    super.initState();
    if (widget.abrirEstilo) _pestana = 2;
    _i = coches.indexWhere((c) => c.id == p.seleccionado).clamp(0, coches.length - 1);
    _pc = PageController(initialPage: _i, viewportFraction: .62);
    _matricula.text = p.estiloDe(actual.id).matricula;
  }

  @override
  void dispose() {
    _pc.dispose();
    _matricula.dispose();
    super.dispose();
  }

  Widget _imagen(CocheDef c, double alto) =>
      c.archivo != null && !kIsWeb ? Image.file(File(c.archivo!), height: alto, fit: BoxFit.contain) : Image.asset('assets/images/${c.asset}', height: alto, fit: BoxFit.contain);

  void _avisar(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), duration: const Duration(seconds: 2)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: FondoSynthwave(velocidad: .3)),
        Positioned.fill(child: Container(color: Colors.black.withValues(alpha: .45))),
        SafeArea(
          child: ListenableBuilder(
            listenable: p,
            builder: (context, _) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(children: [
                  CabeceraNeon(titulo: 'Garaje', derecha: ChipMonedas(p.monedas)),
                  SizedBox(height: 190, child: _carrusel()),
                  Text(actual.nombre, style: Theme.of(context).textTheme.titleLarge),
                  Text('${actual.tipo.nombre}${actual.personalizado ? ' · personalizado' : ''}', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  _pestanas(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                      child: switch (_pestana) {
                        0 => _stats(),
                        1 => _mejoras(),
                        _ => _estilo(),
                      },
                    ),
                  ),
                  _accion(),
                  const SizedBox(height: 12),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _carrusel() {
    return PageView.builder(
      controller: _pc,
      itemCount: coches.length + 1,
      onPageChanged: (i) {
        Audio.efecto('next.mp3', volumen: .5);
        setState(() {
          _i = i;
          if (i < coches.length) _matricula.text = p.estiloDe(coches[i].id).matricula;
        });
      },
      itemBuilder: (context, i) {
        final activo = i == _i;
        if (i == coches.length) {
          return AnimatedScale(
            scale: activo ? 1 : .8,
            duration: const Duration(milliseconds: 200),
            child: GestureDetector(
              onTap: () async {
                await Navigator.of(context).push(rutaFundido(const CrearCocheScreen()));
                setState(() {});
              },
              child: Container(
                margin: const EdgeInsets.all(18),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Neon.magenta, width: 2), color: Colors.black38),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.add_a_photo_rounded, size: 44, color: Neon.magenta),
                  SizedBox(height: 8),
                  Text('Crear mi coche', style: TextStyle(fontWeight: FontWeight.w800)),
                  Text('foto · IA · imagen', style: TextStyle(color: Neon.textoSuave, fontSize: 12)),
                ]),
              ),
            ),
          );
        }
        final c = coches[i];
        final estilo = p.estiloDe(c.id);
        final tiene = p.comprados.contains(c.id);
        return AnimatedScale(
          scale: activo ? 1 : .78,
          duration: const Duration(milliseconds: 200),
          child: Opacity(
            opacity: activo ? 1 : .55,
            child: Stack(alignment: Alignment.bottomCenter, children: [
              if (estilo.underglow != 0)
                Positioned(
                  bottom: 22,
                  child: Container(width: 150, height: 18, decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), boxShadow: [BoxShadow(color: Color(estilo.underglow), blurRadius: 22, spreadRadius: 4)])),
                ),
              Padding(padding: const EdgeInsets.only(bottom: 20), child: _imagen(c, 150)),
              if (!tiene) const Positioned(top: 8, right: 30, child: Icon(Icons.lock_rounded, color: Neon.amarillo)),
              if (p.seleccionado == c.id) const Positioned(top: 8, left: 30, child: Icon(Icons.check_circle_rounded, color: Neon.verde)),
            ]),
          ),
        );
      },
    );
  }

  Widget _pestanas() {
    const nombres = ['Características', 'Mejoras', 'Estilo'];
    if (_i >= coches.length) return const SizedBox.shrink();
    return Wrap(alignment: WrapAlignment.center, runSpacing: 4, children: [
      for (var k = 0; k < 3; k++)
        GestureDetector(
          onTap: () => setState(() => _pestana = k),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: _pestana == k ? Neon.cian.withValues(alpha: .18) : Colors.black26,
              border: Border.all(color: _pestana == k ? Neon.cian : Colors.white24),
            ),
            child: Text(nombres[k], style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: _pestana == k ? Colors.white : Neon.textoSuave)),
          ),
        ),
    ]);
  }

  Widget _stats() {
    if (_i >= coches.length) return const SizedBox.shrink();
    final c = actual;
    final base = c.stats;
    final fin = p.statsFinales(c);
    return PanelNeon(
      child: Column(children: [
        BarraStat(nombre: 'Velocidad', valor: base.velocidad / 12, extra: fin.velocidad - base.velocidad / 12),
        BarraStat(nombre: 'Aceleración', valor: base.aceleracion / 12, extra: fin.aceleracion - base.aceleracion / 12, color: Neon.magenta),
        BarraStat(nombre: 'Manejo', valor: base.manejo / 12, extra: fin.manejo - base.manejo / 12, color: Neon.amarillo),
        BarraStat(nombre: 'Nitro', valor: base.nitro / 12, extra: fin.nitro - base.nitro / 12, color: Neon.naranja),
        const SizedBox(height: 6),
        Text('Velocidad máxima: ${(160 + fin.velocidad * 170).round()} km/h', style: Theme.of(context).textTheme.bodySmall),
        if (c.personalizado) ...[
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: Neon.panel,
                  title: const Text('¿Borrar este coche?'),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Borrar'))],
                ),
              );
              if (ok == true) {
                p.borrarPersonalizado(c.id);
                setState(() => _i = 0);
                _pc.jumpToPage(0);
              }
            },
            icon: const Icon(Icons.delete_outline_rounded, color: Neon.rojo),
            label: const Text('Borrar coche', style: TextStyle(color: Neon.rojo)),
          ),
        ],
      ]),
    );
  }

  Widget _mejoras() {
    if (_i >= coches.length) return const SizedBox.shrink();
    final c = actual;
    final m = p.mejorasDe(c.id);
    final tiene = p.comprados.contains(c.id);
    const desc = ['Más velocidad máxima y aceleración', 'Nitro más largo y se carga más rápido', 'Cambios de carril más rápidos'];
    const iconos = [Icons.speed_rounded, Icons.local_fire_department_rounded, Icons.sports_motorsports_rounded];
    return Column(children: [
      if (!tiene) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('Compra el coche para mejorarlo.', style: Theme.of(context).textTheme.bodySmall)),
      for (var k = 0; k < 3; k++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: PanelNeon(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Icon(iconos[k], color: Neon.cian, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nombresMejora[k], style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(desc[k], style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Row(children: [
                    for (var n = 0; n < costeMejora.length; n++)
                      Container(margin: const EdgeInsets.only(right: 4), width: 26, height: 7, decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), color: n < m[k] ? Neon.verde : Colors.white12)),
                  ]),
                ]),
              ),
              if (m[k] < costeMejora.length)
                BotonNeon(
                  texto: '${costeMejora[m[k]]}',
                  icono: Icons.upgrade_rounded,
                  onTap: tiene && p.monedas >= costeMejora[m[k]]
                      ? () {
                          if (p.mejorar(c.id, k)) {
                            Audio.efecto('selected.mp3');
                            setState(() {});
                          }
                        }
                      : null,
                )
              else
                const Text('MÁX', style: TextStyle(color: Neon.verde, fontWeight: FontWeight.w900)),
            ]),
          ),
        ),
    ]);
  }

  Widget _estilo() {
    if (_i >= coches.length) return const SizedBox.shrink();
    final c = actual;
    final e = p.estiloDe(c.id);
    Widget colores(String titulo, int actualColor, void Function(int) cambiar) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final col in coloresNeon)
                GestureDetector(
                  onTap: () {
                    cambiar(col);
                    p.guardar();
                  },
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: col == 0 ? Colors.transparent : Color(col),
                      border: Border.all(color: col == actualColor ? Colors.white : Colors.white24, width: col == actualColor ? 3 : 1),
                      boxShadow: col == 0 ? null : [BoxShadow(color: Color(col).withValues(alpha: .6), blurRadius: 8)],
                    ),
                    child: col == 0 ? const Icon(Icons.block, size: 18, color: Colors.white54) : null,
                  ),
                ),
            ]),
          ]),
        );
    return PanelNeon(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        colores('Luz bajo el coche', e.underglow, (v) => e.underglow = v),
        colores('Llama del nitro', e.nitro, (v) => e.nitro = v),
        colores('Estela de las luces', e.estela, (v) => e.estela = v),
        ChoiceChip(
          avatar: Icon(
            p.giraCompletada
                ? Icons.auto_awesome_rounded
                : Icons.lock_outline_rounded,
            size: 17,
            color: const Color(estelaGiraNeon),
          ),
          label: const Text('Estela Aurora'),
          selected: e.estela == estelaGiraNeon,
          selectedColor: const Color(0xFF1C554E),
          onSelected: p.giraCompletada
              ? (equipar) {
                  e.estela = equipar ? estelaGiraNeon : 0;
                  Audio.efecto('selected.mp3', volumen: .5);
                  p.guardar();
                }
              : null,
        ),
        if (!p.giraCompletada)
          Text(
            'Completa Gira Neón para desbloquearla.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        const SizedBox(height: 12),
        const Text('Matrícula', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: _matricula,
          maxLength: 8,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            hintText: c.id == 'alto' ? 'Vacío = sin matrícula' : 'Vacío = sin cambiar',
            isDense: true,
            counterText: '',
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) {
            e.matricula = v.toUpperCase().trim();
            p.guardar();
          },
        ),
        const SizedBox(height: 12),
        const Text('Pegatina', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in pegatinas)
            ChoiceChip(
              label: Text(t.isEmpty ? 'Ninguna' : t),
              selected: e.pegatina == t,
              onSelected: (_) {
                e.pegatina = t;
                p.guardar();
              },
            ),
        ]),
        if (c.personalizado) Padding(padding: const EdgeInsets.only(top: 8), child: Text('La matrícula y la pegatina solo se dibujan en los coches del juego.', style: Theme.of(context).textTheme.bodySmall)),
      ]),
    );
  }

  Widget _accion() {
    if (_i >= coches.length) {
      return BotonNeon(texto: 'Crear mi coche', icono: Icons.add_a_photo_rounded, onTap: () async {
        await Navigator.of(context).push(rutaFundido(const CrearCocheScreen()));
        setState(() {});
      });
    }
    final c = actual;
    if (!p.comprados.contains(c.id)) {
      return BotonNeon(
        texto: 'Comprar · ${c.precio}',
        icono: Icons.shopping_cart_rounded,
        colores: const [Neon.amarillo, Neon.naranja],
        onTap: () {
          if (p.monedas < c.precio) {
            _avisar('Te faltan ${c.precio - p.monedas} monedas.');
            return;
          }
          if (p.comprar(c)) {
            Audio.efecto('selected.mp3');
            _avisar('¡${c.nombre} es tuyo!');
          }
        },
      );
    }
    if (p.seleccionado == c.id) return const BotonNeon(texto: 'Seleccionado', icono: Icons.check_rounded, onTap: null);
    return BotonNeon(
      texto: 'Usar este coche',
      icono: Icons.check_rounded,
      onTap: () {
        Audio.efecto('selected.mp3');
        p.seleccionar(c.id);
      },
    );
  }
}
