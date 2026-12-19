import '../../config/game_config.dart';
import '../models/game_state.dart';
import '../models/match_mode.dart';
import '../models/player_state.dart';
import '../models/territory_mask.dart';
import 'territory_system.dart';

class MovementSystem {
  MovementSystem(this._territorio);

  final TerritorySystem _territorio;
  int ultimasGanadas = 0;

  void mover(GameState estado) {
    ultimasGanadas = 0;
    for (final jugador in estado.jugadores) {
      if (!jugador.vivo || jugador.direccion == Direccion.ninguna) {
        continue;
      }
      final cada = jugador.rapido(estado.tick)
          ? GameConfig.ticksPorPasoRapido
          : GameConfig.ticksPorPaso;
      if (estado.tick % cada != 0) {
        continue;
      }
      _paso(estado, jugador);
    }
  }

  void _paso(GameState estado, PlayerState jugador) {
    final nx = jugador.x + jugador.direccion.dx;
    final ny = jugador.y + jugador.direccion.dy;
    final mascara = estado.mascara;
    if (!mascara.dentro(nx, ny)) {
      return;
    }
    final celda = mascara.en(nx, ny);
    if (celda >= 2 && celda != mascara.trazoDe(jugador.slot)) {
      return;
    }
    if (jugador.trazando && celda == mascara.trazoDe(jugador.slot)) {
      _golpear(estado, jugador);
      return;
    }
    if (!jugador.trazando && celda == TerritoryMask.segura) {
      jugador.x = nx;
      jugador.y = ny;
      return;
    }
    if (!jugador.trazando && celda == TerritoryMask.cubierta) {
      jugador.trazando = true;
      jugador.x = nx;
      jugador.y = ny;
      mascara.poner(nx, ny, mascara.trazoDe(jugador.slot));
      jugador.pasosTrazo = 1;
      return;
    }
    if (jugador.trazando && celda == TerritoryMask.cubierta) {
      jugador.x = nx;
      jugador.y = ny;
      mascara.poner(nx, ny, mascara.trazoDe(jugador.slot));
      jugador.pasosTrazo++;
      return;
    }
    if (jugador.trazando && celda == TerritoryMask.segura) {
      jugador.x = nx;
      jugador.y = ny;
      ultimasGanadas += _territorio.cerrar(estado, jugador);
    }
  }

  void golpear(GameState estado, PlayerState jugador) => _golpear(estado, jugador);

  void _golpear(GameState estado, PlayerState jugador) {
    if (!jugador.vivo || jugador.invulnerable(estado.tick) || jugador.conEscudo(estado.tick)) {
      return;
    }
    estado.mascara.borrarTrazo(jugador.slot);
    jugador.trazando = false;
    jugador.pasosTrazo = 0;
    jugador.vidas--;
    if (jugador.vidas <= 0) {
      jugador.vivo = false;
      jugador.direccion = Direccion.ninguna;
      return;
    }
    final segura = estado.mascara.celdaSeguraCercana(jugador.x, jugador.y);
    if (segura != null) {
      jugador.x = segura.$1;
      jugador.y = segura.$2;
    }
    jugador.invulnerableHasta = estado.tick + GameConfig.ticksInvulnerable;
    jugador.direccion = Direccion.ninguna;
  }
}
