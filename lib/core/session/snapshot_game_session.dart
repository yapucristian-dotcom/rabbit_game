import '../events/game_event.dart';
import '../models/game_state.dart';
import '../models/match_mode.dart';
import '../models/player_state.dart';
import '../models/territory_mask.dart';
import '../systems/movement_system.dart';
import '../systems/territory_system.dart';
import 'game_session.dart';

/// Cliente remoto: predice su conejo al instante y reconcilia con el snapshot del anfitrión.
class SnapshotGameSession implements GameSession {
  SnapshotGameSession({
    required GameState inicial,
    required this.slotLocal,
    this.onLocalInput,
  }) : _estado = inicial.copia();

  final int slotLocal;
  final void Function(GameEvent event)? onLocalInput;
  final List<void Function()> _oyentes = [];
  final List<CambiarDireccion> _pendientes = [];
  final TerritorySystem _territorio = TerritorySystem();
  late final MovementSystem _movimiento = MovementSystem(_territorio);
  GameState _estado;
  int _seq = 0;
  int _ultimoTick = -1;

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
        _pendientes.add(local);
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
    final nuevo = GameState.fromJson(json);
    if (nuevo.tick <= _ultimoTick) {
      return;
    }
    _ultimoTick = nuevo.tick;
    final tickLocal = _estado.tick;
    final predicho = _jugadorLocal()?.copia();
    final mascaraPredicha = _estado.mascara.copia();
    _estado = nuevo;
    if (tickLocal > _estado.tick) {
      _estado.tick = tickLocal;
    }
    final procesado = slotLocal < nuevo.ultimoSeq.length ? nuevo.ultimoSeq[slotLocal] : 0;
    _pendientes.removeWhere((item) => item.seq <= procesado);
    if (predicho != null && _conservarPrediccion(predicho)) {
      _restaurarPrediccion(predicho, mascaraPredicha);
    }
    for (final pendiente in _pendientes) {
      _pintarDireccion(pendiente);
    }
    _avisar();
  }

  void _predecirPaso() {
    if (_estado.pausado || _estado.fase != FasePartida.jugando) {
      return;
    }
    _estado.tick++;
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
    _avisar();
  }

  /// El snapshot llega atrasado: si el conejo local va un poco adelante y sigue
  /// vivo, se queda en la predicción para no frenarlo en cada paquete.
  bool _conservarPrediccion(PlayerState predicho) {
    final actual = _jugadorLocal();
    if (actual == null || !actual.vivo || !predicho.vivo) {
      return false;
    }
    if (actual.vidas != predicho.vidas) {
      return false;
    }
    final dist = (predicho.x - actual.x).abs() + (predicho.y - actual.y).abs();
    if (dist == 0) {
      return _pendientes.isNotEmpty;
    }
    return dist <= 3;
  }

  void _restaurarPrediccion(PlayerState predicho, TerritoryMask mascaraPredicha) {
    final actual = _jugadorLocal();
    if (actual == null || !actual.vivo || !predicho.vivo) {
      return;
    }
    actual.x = predicho.x;
    actual.y = predicho.y;
    actual.trazando = predicho.trazando;
    actual.pasosTrazo = predicho.pasosTrazo;
    actual.direccion = predicho.direccion;
    final marca = _estado.mascara.trazoDe(slotLocal);
    for (var i = 0; i < mascaraPredicha.celdas.length; i++) {
      if (mascaraPredicha.celdas[i] == marca) {
        _estado.mascara.celdas[i] = marca;
      }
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
