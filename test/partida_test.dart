import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/config/game_config.dart';
import 'package:rabbit_panic/core/events/game_event.dart';
import 'package:rabbit_panic/core/models/match_mode.dart';
import 'package:rabbit_panic/core/session/local_game_session.dart';
import 'package:rabbit_panic/core/session/snapshot_game_session.dart';
import 'package:rabbit_panic/core/systems/collision_system.dart';
import 'package:rabbit_panic/core/systems/movement_system.dart';
import 'package:rabbit_panic/core/systems/territory_system.dart';

LocalGameSession _sesion({int delay = 0}) {
  return LocalGameSession(
    asientos: const [AsientoPartida(slot: 0)],
    hostInputDelayTicks: delay,
    semilla: 7,
  );
}

void main() {
  test('El escudo evita perder vida', () {
    final sesion = _sesion();
    final jugador = sesion.state.jugadores.first;
    jugador.trazando = true;
    jugador.escudoHasta = 999;
    CollisionSystem(MovementSystem(TerritorySystem())).golpear(sesion.state, jugador);
    expect(jugador.vidas, GameConfig.vidasIniciales);
  });

  test('Sin escudo, un golpe quita una vida y borra el trazo', () {
    final sesion = _sesion();
    final jugador = sesion.state.jugadores.first;
    jugador.trazando = true;
    sesion.state.mascara.poner(jugador.x, jugador.y - 1, sesion.state.mascara.trazoDe(0));
    CollisionSystem(MovementSystem(TerritorySystem())).golpear(sesion.state, jugador);
    expect(jugador.vidas, GameConfig.vidasIniciales - 1);
    expect(jugador.trazando, isFalse);
  });

  test('Congelar detiene a los enemigos', () {
    final sesion = _sesion();
    final jefe = sesion.state.enemigos.first;
    final x = jefe.x;
    final y = jefe.y;
    sesion.state.congeladoHasta = 9999;
    for (var i = 0; i < 20; i++) {
      sesion.apply(const TickPartida());
    }
    expect(jefe.x, x);
    expect(jefe.y, y);
  });

  test('Al llegar al 80% la partida cooperativa se gana', () {
    final sesion = _sesion();
    for (var y = 1; y < sesion.state.mascara.filas - 1; y++) {
      for (var x = 1; x < sesion.state.mascara.columnas - 1; x++) {
        sesion.state.mascara.poner(x, y, 1);
      }
    }
    sesion.apply(const TickPartida());
    expect(sesion.state.fase, FasePartida.victoria);
  });

  test('El retraso del anfitrión aplaza el cambio de dirección', () {
    final sesion = _sesion(delay: 3);
    sesion.apply(const CambiarDireccion(slot: 0, direccion: Direccion.derecha, seq: 1));
    expect(sesion.state.jugadores.first.direccion, Direccion.ninguna);
    sesion.apply(const TickPartida());
    sesion.apply(const TickPartida());
    expect(sesion.state.jugadores.first.direccion, Direccion.ninguna);
    sesion.apply(const TickPartida());
    expect(sesion.state.jugadores.first.direccion, Direccion.derecha);
    expect(sesion.state.ultimoSeq[0], 1);
  });

  test('Un trazo cerrado revela territorio', () {
    final sesion = _sesion();
    sesion.apply(const CambiarDireccion(slot: 0, direccion: Direccion.arriba));
    for (var i = 0; i < 40; i++) {
      sesion.apply(const TickPartida());
    }
    expect(sesion.state.jugadores.first.trazando, isTrue);
    sesion.apply(const CambiarDireccion(slot: 0, direccion: Direccion.izquierda));
    for (var i = 0; i < 24; i++) {
      sesion.apply(const TickPartida());
    }
    sesion.apply(const CambiarDireccion(slot: 0, direccion: Direccion.abajo));
    for (var i = 0; i < 48; i++) {
      sesion.apply(const TickPartida());
    }
    expect(sesion.state.jugadores.first.trazando, isFalse);
    expect(sesion.state.porcentaje, greaterThan(0));
  });

  test('El invitado predice y descarta snapshots viejos', () {
    final local = _sesion();
    final remoto = SnapshotGameSession(inicial: local.state, slotLocal: 0);
    remoto.apply(const CambiarDireccion(slot: 0, direccion: Direccion.izquierda));
    expect(remoto.state.jugadores.first.direccion, Direccion.izquierda);

    final viejo = local.state.toJson();
    local.apply(const CambiarDireccion(slot: 0, direccion: Direccion.derecha, seq: 1));
    local.apply(const TickPartida());
    remoto.applySnapshot(local.state.toJson());
    expect(remoto.state.tick, local.state.tick);

    remoto.applySnapshot(viejo);
    expect(remoto.state.tick, local.state.tick);
  });
}
