/// Estela Aurora, disponible para cualquier coche al completar la gira.
const int estelaGiraNeon = 0xFF68FFD0;

enum GiraEtapa {
  ciudad(
    titulo: 'Ciudad neón',
    distancia: 1600,
    semilla: 11,
    descripcion: 'Aprovecha el tráfico para cargar nitro antes de la recta.',
    objetivo1: 'Encadena 3 rozones y después usa el nitro.',
    objetivo2: 'Recoge 10 monedas.',
  ),
  tunel(
    titulo: 'Túnel de pulso',
    distancia: 2000,
    semilla: 24,
    descripcion: 'Atraviesa los arcos de neón y busca una carrera limpia.',
    objetivo1: 'Llega a la meta sin chocar.',
    objetivo2: 'Termina en $tiempoTunel s o menos.',
  ),
  atardecer(
    titulo: 'Atardecer en doble sentido',
    distancia: 2400,
    semilla: 37,
    descripcion: 'Elige cuándo cruzar al carril contrario.',
    objetivo1: 'Recorre 500 m en el carril contrario sin chocar.',
    objetivo2: 'Alcanza un combo ×4.',
  );

  const GiraEtapa({
    required this.titulo,
    required this.distancia,
    required this.semilla,
    required this.descripcion,
    required this.objetivo1,
    required this.objetivo2,
  });

  static const int tiempoTunel = 60;

  final String titulo;
  final int distancia;
  final int semilla;
  final String descripcion;
  final String objetivo1;
  final String objetivo2;
}

class ResultadoGira {
  const ResultadoGira({
    required this.etapa,
    required this.meta,
    required this.objetivo1,
    required this.objetivo2,
    required this.tiempoMs,
  });

  final GiraEtapa etapa;
  final bool meta;
  final bool objetivo1;
  final bool objetivo2;
  final int tiempoMs;
}
