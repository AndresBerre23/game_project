import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../data/catalogo.dart';
import '../data/progreso.dart';
import '../main.dart';
import '../servicios/audio.dart';
import '../servicios/procesar_imagen.dart';
import '../servicios/silueta.dart';
import '../tema.dart';
import '../widgets/neon.dart';

bool get _esMovil => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

/// "Tu coche en NiTRON": tomar foto con silueta, generar con IA (copiar prompt) o subir una imagen.
class CrearCocheScreen extends StatefulWidget {
  const CrearCocheScreen({super.key});

  @override
  State<CrearCocheScreen> createState() => _CrearCocheScreenState();
}

class _CrearCocheScreenState extends State<CrearCocheScreen> {
  TipoCarroceria tipo = TipoCarroceria.hatchback;

  Future<void> _subir({required bool desdeIA}) async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000);
    if (f == null || !mounted) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    await Navigator.of(context).push(rutaFundido(AjusteCocheScreen(bytes: bytes, tipo: tipo)));
    if (mounted && Progreso.i.coche.personalizado) Navigator.of(context).pop();
  }

  Future<void> _foto() async {
    await Navigator.of(context).push(rutaFundido(CamaraSiluetaScreen(tipoInicial: tipo)));
    if (mounted && Progreso.i.coche.personalizado) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              const CabeceraNeon(titulo: 'Crear mi coche'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Convierte tu coche real en un coche de NiTRON. Se ve desde atrás, igual que en la carrera.', style: Theme.of(context).textTheme.bodySmall),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final t in TipoCarroceria.values)
                    ChoiceChip(label: Text(t.nombre), selected: tipo == t, onSelected: (_) => setState(() => tipo = t)),
                ]),
              ),
              if (kIsWeb)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: PanelNeon(color: Neon.amarillo, child: Text('Crear coches está disponible en la app del teléfono.', style: Theme.of(context).textTheme.bodyMedium)),
                ),
              _opcion(
                icono: Icons.photo_camera_rounded,
                titulo: 'Tomar foto',
                texto: 'Fotografía la parte trasera de tu coche dentro de la silueta. La app quita el fondo y lo recorta.',
                color: Neon.cian,
                onTap: _esMovil ? _foto : null,
              ),
              _opcion(
                icono: Icons.auto_awesome_rounded,
                titulo: 'Generar con IA (copiar prompt)',
                texto: 'Copia un prompt listo, pégalo en la IA que prefieras y sube la imagen que te genere.',
                color: Neon.magenta,
                onTap: kIsWeb ? null : () => _dialogoPrompt(),
              ),
              _opcion(
                icono: Icons.upload_rounded,
                titulo: 'Subir imagen',
                texto: 'Una imagen del coche visto desde atrás, mejor con fondo liso.',
                color: Neon.amarillo,
                onTap: kIsWeb ? null : () => _subir(desdeIA: false),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _opcion({required IconData icono, required String titulo, required String texto, required Color color, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
        child: GestureDetector(
          onTap: onTap == null
              ? null
              : () {
                  Audio.efecto('next.mp3', volumen: .6);
                  onTap();
                },
          child: PanelNeon(
            color: color,
            child: Row(children: [
              Container(width: 54, height: 54, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2)), child: Icon(icono, color: color, size: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(texto, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white54),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _dialogoPrompt() async {
    final modelo = TextEditingController(), color = TextEditingController(), detalles = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Neon.panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 18),
        child: StatefulBuilder(builder: (ctx, set) {
          final prompt = promptCoche(modelo: modelo.text, color: color.text, tipo: tipo, detalles: detalles.text);
          return SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              const NeonText('Generar con IA', tamano: 22, brillo: Neon.magenta),
              const SizedBox(height: 12),
              TextField(controller: modelo, onChanged: (_) => set(() {}), decoration: const InputDecoration(labelText: 'Marca y modelo (ej. Chevrolet Alto 2008)', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 10),
              TextField(controller: color, onChanged: (_) => set(() {}), decoration: const InputDecoration(labelText: 'Color', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 10),
              TextField(controller: detalles, onChanged: (_) => set(() {}), decoration: const InputDecoration(labelText: 'Detalles (alerón, rines negros, pegatina…)', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(12), border: Border.all(color: Neon.borde)),
                child: Text(prompt, style: const TextStyle(fontSize: 12.5, color: Neon.textoSuave)),
              ),
              const SizedBox(height: 8),
              Text('Consejo: adjunta una foto de tu coche junto al prompt para que se parezca más.', style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: BotonNeon(
                    texto: 'Copiar prompt',
                    icono: Icons.copy_rounded,
                    colores: const [Neon.magenta, Neon.morado],
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: prompt));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt copiado. Pégalo en tu IA favorita.')));
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BotonNeon(
                    texto: 'Subir imagen',
                    icono: Icons.upload_rounded,
                    relleno: false,
                    onTap: () {
                      Navigator.pop(ctx);
                      _subir(desdeIA: true);
                    },
                  ),
                ),
              ]),
            ]),
          );
        }),
      ),
    );
  }
}

// ------------------------------------------------------------------ Cámara con silueta
class CamaraSiluetaScreen extends StatefulWidget {
  const CamaraSiluetaScreen({super.key, required this.tipoInicial});
  final TipoCarroceria tipoInicial;

  @override
  State<CamaraSiluetaScreen> createState() => _CamaraSiluetaScreenState();
}

class _CamaraSiluetaScreenState extends State<CamaraSiluetaScreen> {
  CameraController? _cam;
  String? _error;
  late TipoCarroceria tipo = widget.tipoInicial;
  bool _tomando = false;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    try {
      final camaras = await availableCameras();
      final trasera = camaras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => camaras.first);
      final cam = CameraController(trasera, ResolutionPreset.high, enableAudio: false);
      await cam.initialize();
      if (!mounted) {
        cam.dispose();
        return;
      }
      setState(() => _cam = cam);
    } catch (e) {
      setState(() => _error = 'No se pudo abrir la cámara. Revisa el permiso de cámara.');
    }
  }

  @override
  void dispose() {
    _cam?.dispose();
    super.dispose();
  }

  /// Caja de la silueta en fracciones de la vista previa (igual a fracciones de la foto).
  ({double l, double t, double w, double h}) _caja(double aspectoVista) {
    const ancho = .86;
    final alto = ancho * aspectoVista / Silueta.aspecto(tipo);
    return (l: (1 - ancho) / 2, t: .56 - alto / 2, w: ancho, h: alto);
  }

  Future<void> _disparar(double aspectoVista) async {
    if (_cam == null || _tomando) return;
    setState(() => _tomando = true);
    try {
      final f = await _cam!.takePicture();
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      Audio.efecto('selected.mp3');
      await Navigator.of(context).push(rutaFundido(AjusteCocheScreen(bytes: bytes, tipo: tipo, caja: _caja(aspectoVista))));
      if (mounted && Progreso.i.coche.personalizado) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo tomar la foto.')));
    } finally {
      if (mounted) setState(() => _tomando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cam = _cam;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(children: [
          const CabeceraNeon(titulo: 'Foto trasera'),
          const Text('Coloca la parte trasera de tu coche dentro de la silueta', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: _error != null
                  ? Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center))
                  : cam == null
                      ? const CircularProgressIndicator(color: Neon.cian)
                      : LayoutBuilder(builder: (context, c) {
                          // En vertical la vista previa es "alta": ancho / alto = 1 / aspectRatio de la cámara.
                          final aspecto = 1 / cam.value.aspectRatio;
                          final caja = _caja(aspecto);
                          return AspectRatio(
                            aspectRatio: aspecto,
                            child: Stack(fit: StackFit.expand, children: [
                              CameraPreview(cam),
                              CustomPaint(painter: _GuiaPainter(tipo, caja)),
                              Positioned(
                                bottom: 10,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: GestureDetector(
                                    onTap: () => _disparar(aspecto),
                                    child: Container(
                                      width: 74,
                                      height: 74,
                                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
                                      padding: const EdgeInsets.all(6),
                                      child: Container(
                                        decoration: BoxDecoration(shape: BoxShape.circle, gradient: Neon.degradado, boxShadow: [BoxShadow(color: Neon.magenta.withValues(alpha: .7), blurRadius: 16)]),
                                        child: _tomando ? const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ]),
                          );
                        }),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final t in TipoCarroceria.values) ChoiceChip(label: Text(t.nombre), selected: tipo == t, onSelected: (_) => setState(() => tipo = t)),
          ]),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text('Cámara a la altura de las luces · De frente, sin ángulo · Buena luz', textAlign: TextAlign.center, style: TextStyle(color: Neon.textoSuave, fontSize: 12)),
          ),
        ]),
      ),
    );
  }
}

class _GuiaPainter extends CustomPainter {
  _GuiaPainter(this.tipo, this.caja);
  final TipoCarroceria tipo;
  final ({double l, double t, double w, double h}) caja;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(caja.l * size.width, caja.t * size.height, caja.w * size.width, caja.h * size.height);
    // Oscurece fuera de la caja
    canvas.drawPath(Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), Path()..addRect(r.inflate(10))), Paint()..color = Colors.black.withValues(alpha: .35));
    final silueta = Silueta.camino(tipo, r);
    canvas.drawPath(silueta, Paint()..color = Neon.cian.withValues(alpha: .5)..style = PaintingStyle.stroke..strokeWidth = 8..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawPath(silueta, Paint()..color = Neon.cian..style = PaintingStyle.stroke..strokeWidth = 2.5);
    // Esquinas
    final esq = Paint()
      ..color = Neon.magenta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    const l = 24.0;
    final rr = r.inflate(12);
    for (final (p, dx, dy) in [(rr.topLeft, 1.0, 1.0), (rr.topRight, -1.0, 1.0), (rr.bottomLeft, 1.0, -1.0), (rr.bottomRight, -1.0, -1.0)]) {
      canvas.drawPath(Path()..moveTo(p.dx, p.dy + dy * l)..lineTo(p.dx, p.dy)..lineTo(p.dx + dx * l, p.dy), esq);
    }
    // Línea a la altura de las luces
    final y = r.top + r.height * Silueta.alturaLuces(tipo);
    final guion = Paint()
      ..color = const Color(0xCCFF5A6E)
      ..strokeWidth = 1.4;
    for (var x = 8.0; x < size.width - 8; x += 12) {
      canvas.drawLine(Offset(x, y), Offset(x + 6, y), guion);
    }
    final tp = TextPainter(text: const TextSpan(text: 'luces', style: TextStyle(color: Color(0xFFFF8A9A), fontSize: 11, fontWeight: FontWeight.w600)), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(size.width - tp.width - 8, y - tp.height - 2));
  }

  @override
  bool shouldRepaint(_GuiaPainter old) => old.tipo != tipo;
}

// ------------------------------------------------------------------ Ajuste y guardado
class AjusteCocheScreen extends StatefulWidget {
  const AjusteCocheScreen({super.key, required this.bytes, required this.tipo, this.caja});
  final Uint8List bytes;
  final TipoCarroceria tipo;
  final ({double l, double t, double w, double h})? caja;

  @override
  State<AjusteCocheScreen> createState() => _AjusteCocheScreenState();
}

class _AjusteCocheScreenState extends State<AjusteCocheScreen> {
  bool estiloNeon = true;
  late bool taparPlaca = widget.caja != null;
  Uint8List? resultado;
  bool procesando = true;
  bool fallo = false;
  final nombre = TextEditingController(text: 'Mi coche');

  @override
  void initState() {
    super.initState();
    _procesar();
  }

  @override
  void dispose() {
    nombre.dispose();
    super.dispose();
  }

  Future<void> _procesar() async {
    setState(() => procesando = true);
    final r = await compute(procesarImagenCoche, TrabajoImagen(bytes: widget.bytes, tipo: widget.tipo, caja: widget.caja, taparPlaca: taparPlaca, estiloNeon: estiloNeon));
    if (!mounted) return;
    setState(() {
      resultado = r;
      fallo = r == null;
      procesando = false;
    });
  }

  Future<void> _guardar() async {
    final r = resultado;
    if (r == null) return;
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/coches');
    await dir.create(recursive: true);
    final id = 'propio_${DateTime.now().millisecondsSinceEpoch}';
    final f = File('${dir.path}/$id.png');
    await f.writeAsBytes(r);
    final ancho = switch (widget.tipo) {
      TipoCarroceria.hatchback => 1.65,
      TipoCarroceria.sedan => 1.8,
      TipoCarroceria.suv => 1.85,
      TipoCarroceria.deportivo => 1.98,
    };
    Progreso.i.agregarPersonalizado(CocheDef(
      id: id,
      nombre: nombre.text.trim().isEmpty ? 'Mi coche' : nombre.text.trim(),
      precio: 0,
      anchoM: ancho,
      stats: const Stats(velocidad: 6, aceleracion: 6, manejo: 6, nitro: 6),
      tipo: widget.tipo,
      archivo: f.path,
      personalizado: true,
    ));
    Audio.efecto('selected.mp3');
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              const CabeceraNeon(titulo: 'Ajustar coche'),
              Container(
                height: 260,
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Neon.borde),
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2A0A52), Color(0xFF0A0217)]),
                ),
                alignment: Alignment.center,
                child: procesando
                    ? const Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: Neon.cian), SizedBox(height: 10), Text('Quitando el fondo…')])
                    : fallo
                        ? const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text('No encontré el coche en la imagen. Prueba con fondo más liso o encuadrando mejor dentro de la silueta.', textAlign: TextAlign.center),
                          )
                        : Padding(padding: const EdgeInsets.all(16), child: Image.memory(resultado!, fit: BoxFit.contain)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: PanelNeon(
                  child: Column(children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Estilo neón'),
                      subtitle: const Text('Menos colores y contorno brillante, para que encaje con el juego'),
                      value: estiloNeon,
                      onChanged: procesando
                          ? null
                          : (v) {
                              estiloNeon = v;
                              _procesar();
                            },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tapar matrícula'),
                      subtitle: const Text('Pone una placa "NITRON" encima, por privacidad'),
                      value: taparPlaca,
                      onChanged: procesando
                          ? null
                          : (v) {
                              taparPlaca = v;
                              _procesar();
                            },
                    ),
                    const SizedBox(height: 6),
                    TextField(controller: nombre, maxLength: 18, decoration: const InputDecoration(labelText: 'Nombre del coche', border: OutlineInputBorder(), isDense: true)),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                BotonNeon(texto: 'Otra foto', icono: Icons.replay_rounded, relleno: false, onTap: () => Navigator.of(context).pop()),
                const SizedBox(width: 12),
                BotonNeon(texto: 'Guardar', icono: Icons.check_rounded, onTap: resultado == null || procesando ? null : _guardar),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
