import '../../config/game_config.dart';
import '../models/enemy_state.dart';
import '../models/game_state.dart';
import '../models/match_mode.dart';
import '../models/territory_mask.dart';

class EnemySystem {
  void mover(GameState estado) {
    if (estado.enemigosCongelados) {
      return;
    }
    for (final enemigo in estado.enemigos) {
      final cada = switch (enemigo.tipo) {
        TipoEnemigo.jefe => GameConfig.ticksPorPasoJefe,
        TipoEnemigo.flotante => GameConfig.ticksPorPasoFlotante,
        TipoEnemigo.chispa => GameConfig.ticksPorPasoChispa,
      };
      if (estado.tick % cada != 0) {
        continue;
      }
      if (enemigo.tipo == TipoEnemigo.chispa) {
        _moverChispa(estado.mascara, enemigo);
      } else {
        _moverInterior(estado.mascara, enemigo);
      }
    }
  }

  void _moverInterior(TerritoryMask mascara, EnemyState enemigo) {
    var nx = enemigo.x + enemigo.dx;
    var ny = enemigo.y + enemigo.dy;
    if (!mascara.esCubierta(nx, enemigo.y)) {
      enemigo.dx = -enemigo.dx;
      nx = enemigo.x + enemigo.dx;
    }
    if (!mascara.esCubierta(enemigo.x, ny)) {
      enemigo.dy = -enemigo.dy;
      ny = enemigo.y + enemigo.dy;
    }
    if (mascara.esCubierta(nx, enemigo.y)) {
      enemigo.x = nx;
    }
    if (mascara.esCubierta(enemigo.x, ny)) {
      enemigo.y = ny;
    }
  }

  void _moverChispa(TerritoryMask mascara, EnemyState enemigo) {
    const dirs = [
      (1, 0),
      (0, 1),
      (-1, 0),
      (0, -1),
    ];
    bool sirve(int x, int y) {
      if (!mascara.esSegura(x, y)) {
        return false;
      }
      return mascara.esCubierta(x + 1, y) ||
          mascara.esCubierta(x - 1, y) ||
          mascara.esCubierta(x, y + 1) ||
          mascara.esCubierta(x, y - 1) ||
          x == 0 ||
          y == 0 ||
          x == mascara.columnas - 1 ||
          y == mascara.filas - 1;
    }

    final frenteX = enemigo.x + enemigo.dx;
    final frenteY = enemigo.y + enemigo.dy;
    if (sirve(frenteX, frenteY)) {
      enemigo.x = frenteX;
      enemigo.y = frenteY;
      enemigo.mirarSegunPaso();
      return;
    }
    for (final dir in dirs) {
      final nx = enemigo.x + dir.$1;
      final ny = enemigo.y + dir.$2;
      if (sirve(nx, ny) && !(dir.$1 == -enemigo.dx && dir.$2 == -enemigo.dy)) {
        enemigo.dx = dir.$1;
        enemigo.dy = dir.$2;
        enemigo.x = nx;
        enemigo.y = ny;
        enemigo.mirarSegunPaso();
        return;
      }
    }
    enemigo.dx = -enemigo.dx;
    enemigo.dy = -enemigo.dy;
    enemigo.mirarSegunPaso();
  }
}
