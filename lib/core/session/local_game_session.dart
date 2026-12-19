import 'dart:math' as math;

import '../../config/game_config.dart';
import '../events/game_event.dart';
import '../models/enemy_state.dart';
import '../models/game_state.dart';
import '../models/match_mode.dart';
import '../models/player_state.dart';
import '../models/territory_mask.dart';
import '../systems/collision_system.dart';
import '../systems/enemy_system.dart';
import '../systems/item_system.dart';
import '../systems/match_system.dart';
import '../systems/movement_system.dart';
import '../systems/territory_system.dart';
import 'game_session.dart';

class AsientoPartida {
  const AsientoPartida({
    required this.slot,
    this.esBot = false,
  });

  final int slot;
  final bool esBot;
}

/// Partida local o anfitrión autoritativo.
class LocalGameSession implements GameSession {
  LocalGameSession({
    required List<AsientoPartida> asientos,
    this.modo = MatchMode.cooperativo,
    this.hostInputDelayTicks = 0,
    this.semilla = 1,
    math.Random? random,
    this.onLocalInput,
  }) : _rng = random ?? math.Random(semilla) {
    _estado = _crear(asientos);
  }

  final MatchMode modo;
  final int hostInputDelayTicks;
  final int semilla;
  final math.Random _rng;
  final void Function(GameEvent event)? onLocalInput;
  final List<void Function()> _oyentes = [];
  final List<_EntradaRetrasada> _cola = [];
  late GameState _estado;

  final TerritorySystem _territorio = TerritorySystem();
  late final MovementSystem _movimiento = MovementSystem(_territorio);
  final EnemySystem _enemigos = EnemySystem();
  late final CollisionSystem _choques = CollisionSystem(_movimiento);
  late final ItemSystem _items = ItemSystem(_rng);
  final MatchSystem _partida = MatchSystem();

  @override
  GameState get state => _estado;

  GameState _crear(List<AsientoPartida> asientos) {
    final mascara = TerritoryMask();
    final inicios = [
      (GameConfig.columnas ~/ 2, GameConfig.filas - 1),
      (GameConfig.columnas ~/ 2, 0),
      (0, GameConfig.filas ~/ 2),
      (GameConfig.columnas - 1, GameConfig.filas ~/ 2),
    ];
    return GameState(
      mascara: mascara,
      jugadores: [
        for (final asiento in asientos)
          PlayerState(
            slot: asiento.slot,
            x: inicios[asiento.slot].$1,
            y: inicios[asiento.slot].$2,
            vidas: GameConfig.vidasIniciales,
            esBot: asiento.esBot,
          ),
      ],
      enemigos: [
        EnemyState(tipo: TipoEnemigo.jefe, x: 30, y: 50, dx: 1, dy: 1),
        EnemyState(tipo: TipoEnemigo.flotante, x: 44, y: 70, dx: -1, dy: 1),
        EnemyState(tipo: TipoEnemigo.flotante, x: 18, y: 36, dx: 1, dy: -1),
        EnemyState(tipo: TipoEnemigo.chispa, x: 8, y: 0, dx: 1, dy: 0),
      ],
      items: [],
      modo: modo,
      semilla: semilla,
    );
  }

  @override
  void apply(GameEvent event) {
    _aplicar(event, remoto: false);
    if (onLocalInput != null && event is CambiarDireccion) {
      onLocalInput!(event);
    }
  }

  @override
  void applyRemote(GameEvent event) {
    _aplicar(event, remoto: true);
  }

  void _aplicar(GameEvent event, {required bool remoto}) {
    switch (event) {
      case CambiarDireccion():
        if (hostInputDelayTicks > 0 && !remoto) {
          _cola.add(_EntradaRetrasada(event, _estado.tick + hostInputDelayTicks));
        } else {
          _direccion(event);
        }
      case TickPartida():
        _tick();
      case PausarPartida():
        _estado.pausado = event.pausado;
        _avisar();
      case ReiniciarPartida():
        _estado = _crear([
          for (final jugador in _estado.jugadores)
            AsientoPartida(slot: jugador.slot, esBot: jugador.esBot),
        ]);
        _cola.clear();
        _avisar();
    }
  }

  void _direccion(CambiarDireccion event) {
    if (event.slot < 0 || event.slot >= _estado.jugadores.length) {
      // slots may not be dense if we index by list position
    }
    for (final jugador in _estado.jugadores) {
      if (jugador.slot == event.slot && jugador.vivo) {
        jugador.direccion = event.direccion;
        if (event.seq > _estado.ultimoSeq[jugador.slot]) {
          _estado.ultimoSeq[jugador.slot] = event.seq;
        }
      }
    }
  }

  void _tick() {
    if (_estado.pausado || _estado.fase != FasePartida.jugando) {
      return;
    }
    _estado.tick++;
    _cola.removeWhere((entrada) {
      if (entrada.enTick <= _estado.tick) {
        _direccion(entrada.evento);
        return true;
      }
      return false;
    });
    for (final jugador in _estado.jugadores) {
      if (jugador.esBot && jugador.vivo) {
        jugador.direccion = _pensarBot(jugador);
      }
    }
    _movimiento.mover(_estado);
    _enemigos.mover(_estado);
    _choques.resolver(_estado);
    _items.actualizar(_estado, ganadas: _movimiento.ultimasGanadas);
    _partida.revisar(_estado);
    _avisar();
  }

  Direccion _pensarBot(PlayerState bot) {
    if (bot.trazando) {
      if (bot.pasosTrazo < 8) {
        return bot.direccion == Direccion.ninguna ? Direccion.arriba : bot.direccion;
      }
      if (bot.y > 1 && _estado.mascara.esSegura(bot.x, bot.y - 1) == false) {
        return Direccion.arriba;
      }
      return Direccion.abajo;
    }
    if (_estado.tick % 90 == bot.slot * 7) {
      return Direccion.arriba;
    }
    return bot.direccion == Direccion.ninguna ? Direccion.derecha : bot.direccion;
  }

  int? ganadorCompetitivo() => _partida.ganadorCompetitivo(_estado);

  @override
  void addListener(void Function() listener) => _oyentes.add(listener);

  @override
  void removeListener(void Function() listener) => _oyentes.remove(listener);

  void _avisar() {
    for (final oyente in [..._oyentes]) {
      oyente();
    }
  }
}

class _EntradaRetrasada {
  _EntradaRetrasada(this.evento, this.enTick);

  final CambiarDireccion evento;
  final int enTick;
}
