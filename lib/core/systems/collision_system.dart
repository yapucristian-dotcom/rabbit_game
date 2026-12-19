import '../models/enemy_state.dart';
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
        final chispaCerca = enemigo.tipo == TipoEnemigo.chispa &&
            jugador.trazando &&
            (enemigo.x - jugador.x).abs() + (enemigo.y - jugador.y).abs() <= 1;
        if ((jugador.trazando && _tocaTrazo(estado, jugador, enemigo)) ||
            (tocaJugador && jugador.trazando) ||
            chispaCerca) {
          _movimiento.golpear(estado, jugador);
          break;
        }
      }
    }
  }

  /// El jefe y el flotante rebotan en el trazo, así que “tocarlo” es quedar
  /// en la celda de al lado, no pisarla.
  bool _tocaTrazo(GameState estado, PlayerState jugador, EnemyState enemigo) {
    final marca = estado.mascara.trazoDe(jugador.slot);
    bool esTrazo(int x, int y) =>
        estado.mascara.dentro(x, y) && estado.mascara.en(x, y) == marca;
    if (esTrazo(enemigo.x, enemigo.y)) {
      return true;
    }
    return esTrazo(enemigo.x + 1, enemigo.y) ||
        esTrazo(enemigo.x - 1, enemigo.y) ||
        esTrazo(enemigo.x, enemigo.y + 1) ||
        esTrazo(enemigo.x, enemigo.y - 1);
  }

  void golpear(GameState estado, PlayerState jugador) {
    _movimiento.golpear(estado, jugador);
  }
}
