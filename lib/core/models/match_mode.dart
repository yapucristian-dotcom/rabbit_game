enum MatchMode { cooperativo, competitivo }

enum FasePartida { jugando, victoria, derrota }

enum Direccion { ninguna, arriba, abajo, izquierda, derecha }

enum TipoEnemigo { jefe, flotante, chispa }

enum TipoItem { zanahoria, corazon, reloj, estrella }

extension DireccionPaso on Direccion {
  int get dx => switch (this) {
        Direccion.izquierda => -1,
        Direccion.derecha => 1,
        _ => 0,
      };

  int get dy => switch (this) {
        Direccion.arriba => -1,
        Direccion.abajo => 1,
        _ => 0,
      };
}
