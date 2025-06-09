class MonedaModelo {
  double posicionX; // Posición horizontal
  double posicionY; // Posición vertical
  int carril;       // 0 = izquierdo, 1 = centro, 2 = derecho

  MonedaModelo({
    required this.posicionX,
    required this.posicionY,
    required this.carril,
  });

  // Mueve la moneda hacia abajo en la pantalla
  void actualizarPosicion(double velocidad) {
    posicionY += velocidad;
  }
}