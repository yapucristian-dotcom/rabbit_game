import '../models/game_state.dart';
import '../models/match_mode.dart';
import '../models/player_state.dart';

class TerritorySystem {
  int cerrar(GameState estado, PlayerState jugador) {
    final jefe = estado.enemigos.first;
    final ganadas = estado.mascara.cerrarTrazo(
      slot: jugador.slot,
      jefeX: jefe.x,
      jefeY: jefe.y,
    );
    jugador.trazando = false;
    jugador.pasosTrazo = 0;
    final interior = (estado.mascara.columnas - 2) * (estado.mascara.filas - 2);
    if (interior > 0) {
      jugador.porcentaje += ganadas * 100 / interior;
    }
    estado.capturas++;
    _reubicarEnemigos(estado);
    return ganadas;
  }

  void _reubicarEnemigos(GameState estado) {
    for (final enemigo in estado.enemigos) {
      if (enemigo.tipo == TipoEnemigo.chispa) {
        if (!estado.mascara.esSegura(enemigo.x, enemigo.y)) {
          final segura = estado.mascara.celdaSeguraCercana(enemigo.x, enemigo.y);
          if (segura != null) {
            enemigo.x = segura.$1;
            enemigo.y = segura.$2;
          }
        }
        continue;
      }
      if (!estado.mascara.esCubierta(enemigo.x, enemigo.y)) {
        final cubierta = estado.mascara.celdaCubiertaCercana(enemigo.x, enemigo.y);
        if (cubierta != null) {
          enemigo.x = cubierta.$1;
          enemigo.y = cubierta.$2;
        }
      }
    }
  }
}
