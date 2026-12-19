import '../models/match_mode.dart';

sealed class GameEvent {
  const GameEvent();
}

class CambiarDireccion extends GameEvent {
  const CambiarDireccion({
    required this.slot,
    required this.direccion,
    this.seq = 0,
  });

  final int slot;
  final Direccion direccion;
  final int seq;
}

class TickPartida extends GameEvent {
  const TickPartida();
}

class PausarPartida extends GameEvent {
  const PausarPartida(this.pausado);

  final bool pausado;
}

class ReiniciarPartida extends GameEvent {
  const ReiniciarPartida();
}
