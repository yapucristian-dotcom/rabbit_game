/// Constantes de balanceo de Rabbit Panic.
abstract final class GameConfig {
  static const int columnas = 72;
  static const int filas = 128;
  static const int ticksPorSegundo = 60;
  static const int metaPorcentaje = 80;
  static const int vidasIniciales = 3;
  static const int segundosPartida = 180;
  static const int ticksPorPaso = 4;
  static const int ticksPorPasoRapido = 2;
  static const int ticksPorPasoJefe = 10;
  static const int ticksPorPasoFlotante = 14;
  static const int ticksPorPasoChispa = 6;
  static const int duracionPowerTicks = ticksPorSegundo * 8;
  static const int ticksInvulnerable = 90;
  static const int capturaGrande = 80;
  static const int maxJugadores = 4;

  /// Tamaño visual en celdas. El tablero es estrecho en el celular.
  static const double escalaConejo = 3.6;
  static const double escalaJefe = 4.8;
  static const double escalaGato = 3.4;
  static const int hostInputDelayTicksOnline = 4;
}
