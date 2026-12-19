import '../../config/game_config.dart';
import '../models/game_state.dart';
import '../models/match_mode.dart';

class MatchSystem {
  void revisar(GameState estado) {
    if (estado.fase != FasePartida.jugando) {
      return;
    }
    final vivos = estado.jugadores.where((jugador) => jugador.vivo).length;
    if (vivos == 0) {
      estado.fase = FasePartida.derrota;
      return;
    }
    final llego = estado.porcentaje >= GameConfig.metaPorcentaje;
    final tiempo = estado.segundosRestantes <= 0;
    if (!llego && !tiempo) {
      return;
    }
    if (estado.modo == MatchMode.cooperativo) {
      estado.fase = llego ? FasePartida.victoria : FasePartida.derrota;
      return;
    }
    estado.fase = FasePartida.victoria;
  }

  int? ganadorCompetitivo(GameState estado) {
    if (estado.jugadores.isEmpty) {
      return null;
    }
    var mejor = estado.jugadores.first;
    for (final jugador in estado.jugadores.skip(1)) {
      if (jugador.porcentaje > mejor.porcentaje) {
        mejor = jugador;
      }
    }
    return mejor.slot;
  }
}
