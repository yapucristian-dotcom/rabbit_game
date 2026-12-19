import '../models/game_state.dart';
import '../models/match_mode.dart';
import '../models/player_state.dart';
import 'movement_system.dart';

class CollisionSystem {
  CollisionSystem(this._movimiento);

  final MovementSystem _movimiento;

  void resolver(GameState estado) {
    for (final jugador in estado.jugadores) {
      if (!jugador.vivo) {
        continue;
      }
      for (final enemigo in estado.enemigos) {
        final tocaJugador = enemigo.x == jugador.x && enemigo.y == jugador.y;
        final tocaTrazo = jugador.trazando &&
            estado.mascara.dentro(enemigo.x, enemigo.y) &&
            estado.mascara.en(enemigo.x, enemigo.y) == estado.mascara.trazoDe(jugador.slot);
        final chispaCerca = enemigo.tipo == TipoEnemigo.chispa &&
            jugador.trazando &&
            (enemigo.x - jugador.x).abs() + (enemigo.y - jugador.y).abs() <= 1;
        if (tocaTrazo || (tocaJugador && jugador.trazando) || chispaCerca) {
          _movimiento.golpear(estado, jugador);
          break;
        }
      }
    }
  }

  void golpear(GameState estado, PlayerState jugador) {
    _movimiento.golpear(estado, jugador);
  }
}
