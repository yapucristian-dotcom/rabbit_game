import '../events/game_event.dart';
import '../models/game_state.dart';
import 'game_session.dart';

/// Cliente remoto: predice su dirección y reconcilia con el snapshot del anfitrión.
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
        break;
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
    if (nuevo.tick < _ultimoTick) {
      return;
    }
    _ultimoTick = nuevo.tick;
    _estado = nuevo;
    final procesado = slotLocal < nuevo.ultimoSeq.length ? nuevo.ultimoSeq[slotLocal] : 0;
    _pendientes.removeWhere((item) => item.seq <= procesado);
    for (final pendiente in _pendientes) {
      _pintarDireccion(pendiente);
    }
    _avisar();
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
