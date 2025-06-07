import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class SensorServicio {
  // Singleton
  static final SensorServicio _instancia = SensorServicio._internal();
  factory SensorServicio() => _instancia;
  SensorServicio._internal();

  late StreamSubscription<AccelerometerEvent> acelerometroSub;
  final StreamController<double> _streamController = StreamController<double>.broadcast();

  double inclinacionX = 0.0;

  // Inicia la escucha del acelerometro y envía datos al stream
  void iniciarEscucha() {
    acelerometroSub = SensorsPlatform.instance.accelerometerEventStream().listen((AccelerometerEvent event) {
      inclinacionX = event.x;
      _streamController.add(inclinacionX); // Notificar cambios a los suscriptores
    });
  }

  // Detiene la escucha y cierra el stream
  void detenerEscucha() {
    acelerometroSub.cancel();
    _streamController.close();
  }

  // Getter para acceder al stream de inclinación
  Stream<double> get streamInclinacion => _streamController.stream;

  // Obtener el último valor de inclinación sin necesidad de suscribirse al stream
  double obtenerInclinacionActual() => inclinacionX;
}