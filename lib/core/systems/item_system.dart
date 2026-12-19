import 'dart:math' as math;

import '../../config/game_config.dart';
import '../models/game_state.dart';
import '../models/item_state.dart';
import '../models/match_mode.dart';
import '../models/territory_mask.dart';

class ItemSystem {
  ItemSystem(this._rng);

  final math.Random _rng;

  void actualizar(GameState estado, {required int ganadas}) {
    _recoger(estado);
    final periodico = estado.tick > 0 && estado.tick % (GameConfig.ticksPorSegundo * 12) == 0;
    if ((ganadas >= GameConfig.capturaGrande || periodico) && estado.items.length < 2) {
      _aparecer(estado);
    }
  }

  void _recoger(GameState estado) {
    estado.items.removeWhere((item) {
      for (final jugador in estado.jugadores) {
        if (!jugador.vivo || jugador.x != item.x || jugador.y != item.y) {
          continue;
        }
        switch (item.tipo) {
          case TipoItem.zanahoria:
            jugador.velocidadHasta = estado.tick + GameConfig.duracionPowerTicks;
          case TipoItem.corazon:
            jugador.vidas++;
          case TipoItem.reloj:
            estado.congeladoHasta = estado.tick + GameConfig.duracionPowerTicks;
          case TipoItem.estrella:
            jugador.escudoHasta = estado.tick + GameConfig.duracionPowerTicks;
        }
        return true;
      }
      return false;
    });
  }

  void _aparecer(GameState estado) {
    final tipo = TipoItem.values[_rng.nextInt(TipoItem.values.length)];
    for (var intento = 0; intento < 40; intento++) {
      final x = 1 + _rng.nextInt(estado.mascara.columnas - 2);
      final y = 1 + _rng.nextInt(estado.mascara.filas - 2);
      if (estado.mascara.en(x, y) == TerritoryMask.cubierta ||
          estado.mascara.esSegura(x, y)) {
        estado.items.add(ItemState(tipo: tipo, x: x, y: y));
        return;
      }
    }
  }
}
