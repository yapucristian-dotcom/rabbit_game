import '../events/game_event.dart';
import '../models/game_state.dart';
import '../models/match_mode.dart';
import '../models/player_state.dart';
import '../systems/movement_system.dart';
import '../systems/territory_system.dart';
import 'game_session.dart';

class _InputLocal {
  _InputLocal(this.evento, this.tick);

  final CambiarDireccion evento;
  final int tick;
}

/// Cliente remoto: predice su conejo y reconcilia re-simulando desde el snapshot.
class SnapshotGameSession implements GameSession {
  SnapshotGameSession({
    required GameState inicial,
    required this.slotLocal,
    this.onLocalInput,
  }) : _estado = inicial.copia();

  final int slotLocal;
  final void Function(GameEvent event)? onLocalInput;
  final List<void Function()> _oyentes = [];
  final List<_InputLocal> _pendientes = [];
  final TerritorySystem _territorio = TerritorySystem();
  late final MovementSystem _movimiento = MovementSystem(_territorio);
  GameState _estado;
  int _seq = 0;
  int _ultimoTick = -1;

  /// True si el último snapshot corrigió vidas, vivo o un desvío grande.
  bool correccionDura = false;

  @override
  GameState get state => _estado;

  @override
  void apply(GameEvent event) {
    switch (event) {
      case CambiarDireccion():
        _seq++;
        final local = CambiarDireccion(
          slot: slotLocal,
          direccion: event.direccion,
          seq: _seq,
        );
        _pintarDireccion(local);
        _pendientes.add(_InputLocal(local, _estado.tick));
        onLocalInput?.call(local);
        _avisar();
      case TickPartida():
        _predecirPaso();
      case PausarPartida():
        break;
      case ReiniciarPartida():
        break;
    }
  }

  @override
  void applyRemote(GameEvent event) {}

  void applySnapshot(Map<String, dynamic> json) {
    final copia = Map<String, dynamic>.from(json);
    if (copia['mascara'] is! String) {
      copia['mascara'] = _estado.toJson()['mascara'];
    }
    final nuevo = GameState.fromJson(copia);
    if (nuevo.tick <= _ultimoTick) {
      return;
    }
    _ultimoTick = nuevo.tick;
    final tickLocal = _estado.tick;
    final predicho = _jugadorLocal()?.copia();
    _estado = nuevo;
    final procesado = slotLocal < nuevo.ultimoSeq.length ? nuevo.ultimoSeq[slotLocal] : 0;
    _pendientes.removeWhere((item) => item.evento.seq <= procesado);
    if (tickLocal > _estado.tick) {
      _reSimular(tickLocal);
      _estado.tick = tickLocal;
    }
    _reconciliar(predicho);
    _avisar();
  }

  void _predecirPaso() {
    if (_estado.pausado || _estado.fase != FasePartida.jugando) {
      return;
    }
    _estado.tick++;
    _moverSoloLocal();
    _avisar();
  }

  void _reSimular(int tickLocal) {
    _aplicarInputsHasta(_estado.tick);
    while (_estado.tick < tickLocal) {
      if (_estado.pausado || _estado.fase != FasePartida.jugando) {
        _estado.tick = tickLocal;
        break;
      }
      _estado.tick++;
      _aplicarInputsHasta(_estado.tick - 1);
      _moverSoloLocal();
    }
    _aplicarInputsHasta(tickLocal);
  }

  void _aplicarInputsHasta(int tick) {
    for (final input in _pendientes) {
      if (input.tick <= tick) {
        _pintarDireccion(input.evento);
      }
    }
  }

  void _moverSoloLocal() {
    final guardadas = [for (final jugador in _estado.jugadores) jugador.direccion];
    for (final jugador in _estado.jugadores) {
      if (jugador.slot != slotLocal) {
        jugador.direccion = Direccion.ninguna;
      }
    }
    _movimiento.mover(_estado);
    for (var i = 0; i < _estado.jugadores.length; i++) {
      if (_estado.jugadores[i].slot != slotLocal) {
        _estado.jugadores[i].direccion = guardadas[i];
      }
    }
  }

  /// Conserva la predicción si el host no cambió vida y el desvío es pequeño.
  void _reconciliar(PlayerState? predicho) {
    correccionDura = false;
    final actual = _jugadorLocal();
    if (predicho == null || actual == null) {
      correccionDura = true;
      return;
    }
    if (actual.vidas != predicho.vidas || actual.vivo != predicho.vivo) {
      correccionDura = true;
      return;
    }
    final dist = (predicho.x - actual.x).abs() + (predicho.y - actual.y).abs();
    if (dist > 6) {
      correccionDura = true;
      return;
    }
    actual.x = predicho.x;
    actual.y = predicho.y;
    actual.direccion = predicho.direccion;
    if (actual.trazando == predicho.trazando) {
      actual.pasosTrazo = predicho.pasosTrazo;
    }
  }

  PlayerState? _jugadorLocal() {
    for (final jugador in _estado.jugadores) {
      if (jugador.slot == slotLocal) {
        return jugador;
      }
    }
    return null;
  }

  void _pintarDireccion(CambiarDireccion event) {
    for (final jugador in _estado.jugadores) {
      if (jugador.slot == event.slot && jugador.vivo) {
        jugador.direccion = event.direccion;
      }
    }
  }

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
