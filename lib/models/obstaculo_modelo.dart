class ObstaculoModelo {
  int carril;       // 0 = izquierdo, 1 = centro, 2 = derecho
  double posicionY; // Posición vertical del obstáculo
  double velocidad; // Velocidad de movimiento del obstáculo

  ObstaculoModelo({
    required this.carril,
    this.posicionY = 0.0, // Inicializado en 0
    this.velocidad = 200.0,
  });

  // Método para mover el obstáculo hacia abajo
  void actualizarPosicion(double deltaSegundos) {
    posicionY += velocidad * deltaSegundos;
  }
}