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

  test('Un gato junto al trazo quita una vida', () {
    final sesion = _sesion();
    final jugador = sesion.state.jugadores.first;
    final jefe = sesion.state.enemigos.first;
    jugador.x = 20;
    jugador.y = 40;
    jugador.trazando = true;
    jugador.direccion = Direccion.ninguna;
    for (var y = 40; y <= 46; y++) {
      sesion.state.mascara.poner(20, y, sesion.state.mascara.trazoDe(0));
    }
    jefe.x = 21;
    jefe.y = 43;
    jefe.dx = -1;
    jefe.dy = 0;
    for (final enemigo in sesion.state.enemigos.skip(1)) {
      enemigo.x = 50;
      enemigo.y = 80;
    }

    sesion.apply(const TickPartida());

    expect(jugador.vidas, GameConfig.vidasIniciales - 1);
    expect(jugador.trazando, isFalse);
    expect(sesion.state.mascara.esTrazo(20, 43), isFalse);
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

  test('Hay dos gatos plomo además del jefe y el negro', () {
    final sesion = _sesion();
    final plomos = sesion.state.enemigos.where((e) => e.tipo == TipoEnemigo.flotante).toList();
    expect(sesion.state.enemigos.first.tipo, TipoEnemigo.jefe);
    expect(plomos, hasLength(2));
    expect(plomos[0].x == plomos[1].x && plomos[0].y == plomos[1].y, isFalse);
  });

  test('El gato negro mira hacia donde corre', () {
    final sesion = _sesion();
    final chispa = sesion.state.enemigos.firstWhere((e) => e.tipo == TipoEnemigo.chispa);
    expect(chispa.mira, 1);
    for (var i = 0; i < 3000; i++) {
      sesion.apply(const TickPartida());
      if (chispa.dx < 0) {
        break;
      }
    }
    expect(chispa.dx, lessThan(0));
    expect(chispa.mira, -1);
    final copia = sesion.state.toJson();
    expect(copia['enemigos'], isA<List>());
    final recargado = sesion.state.enemigos
        .firstWhere((e) => e.tipo == TipoEnemigo.chispa)
        .toJson();
    expect(recargado['mira'], -1);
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

  test('La jugada remota entra sin el retraso del anfitrión', () {
    final sesion = LocalGameSession(
      asientos: const [AsientoPartida(slot: 0), AsientoPartida(slot: 1)],
      hostInputDelayTicks: 3,
      semilla: 7,
    );
    sesion.applyRemote(const CambiarDireccion(slot: 1, direccion: Direccion.abajo, seq: 1));
    expect(sesion.state.jugadores[1].direccion, Direccion.abajo);
    expect(sesion.state.ultimoSeq[1], 1);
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

    remoto.applySnapshot(local.state.toJson());
    expect(remoto.state.tick, local.state.tick);
  });

  test('Un snapshot atrasado no frena al segundo jugador', () {
    final local = LocalGameSession(
      asientos: const [AsientoPartida(slot: 0), AsientoPartida(slot: 1)],
      semilla: 7,
    );
    final remoto = SnapshotGameSession(inicial: local.state, slotLocal: 1);
    final inicio = remoto.state.jugadores[1].y;
    remoto.apply(const CambiarDireccion(slot: 1, direccion: Direccion.abajo));
    for (var i = 0; i < GameConfig.ticksPorPaso * 3; i++) {
      remoto.apply(const TickPartida());
    }
    expect(remoto.state.jugadores[1].y, inicio + 3);

    local.applyRemote(const CambiarDireccion(slot: 1, direccion: Direccion.abajo, seq: 1));
    for (var i = 0; i < GameConfig.ticksPorPaso; i++) {
      local.apply(const TickPartida());
    }
    expect(local.state.jugadores[1].y, lessThan(remoto.state.jugadores[1].y));

    remoto.applySnapshot(local.state.toJson());
    expect(remoto.state.jugadores[1].y, inicio + 3);
    expect(remoto.state.jugadores[1].direccion, Direccion.abajo);
  });

  test('El invitado mueve su conejo antes del snapshot', () {
    final local = _sesion();
    final remoto = SnapshotGameSession(inicial: local.state, slotLocal: 0);
    final xInicial = remoto.state.jugadores.first.x;
    remoto.apply(const CambiarDireccion(slot: 0, direccion: Direccion.izquierda));
    for (var i = 0; i < GameConfig.ticksPorPaso; i++) {
      remoto.apply(const TickPartida());
    }
    expect(remoto.state.jugadores.first.x, xInicial - 1);

    remoto.applySnapshot(local.state.toJson());
    expect(remoto.state.jugadores.first.x, xInicial - 1);
    expect(remoto.state.jugadores.first.direccion, Direccion.izquierda);
  });
}
