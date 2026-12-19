import 'dart:typed_data';

import '../../config/game_config.dart';

/// Máscara del tablero: 1 byte por celda.
/// 0 cubierta, 1 segura, 2..5 trazo de P1..P4.
class TerritoryMask {
  TerritoryMask({Uint8List? celdas})
      : celdas = celdas ?? Uint8List(GameConfig.columnas * GameConfig.filas) {
    if (celdas == null) {
      reiniciar();
    }
  }

  static const int cubierta = 0;
  static const int segura = 1;

  final Uint8List celdas;

  int get columnas => GameConfig.columnas;
  int get filas => GameConfig.filas;

  int indice(int x, int y) => y * columnas + x;

  bool dentro(int x, int y) => x >= 0 && y >= 0 && x < columnas && y < filas;

  int en(int x, int y) => celdas[indice(x, y)];

  void poner(int x, int y, int valor) {
    celdas[indice(x, y)] = valor;
  }

  bool esSegura(int x, int y) => dentro(x, y) && en(x, y) == segura;

  bool esCubierta(int x, int y) => dentro(x, y) && en(x, y) == cubierta;

  /// Borde seguro que todavía toca zona cubierta: lo que falta por revelar.
  bool esBordePendiente(int x, int y) {
    if (!esSegura(x, y)) {
      return false;
    }
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (dx == 0 && dy == 0) {
          continue;
        }
        if (esCubierta(x + dx, y + dy)) {
          return true;
        }
      }
    }
    return false;
  }

  bool esTrazo(int x, int y) => dentro(x, y) && en(x, y) >= 2;

  int trazoDe(int slot) => 2 + slot;

  void reiniciar() {
    celdas.fillRange(0, celdas.length, cubierta);
    for (var x = 0; x < columnas; x++) {
      poner(x, 0, segura);
      poner(x, filas - 1, segura);
    }
    for (var y = 0; y < filas; y++) {
      poner(0, y, segura);
      poner(columnas - 1, y, segura);
    }
  }

  TerritoryMask copia() => TerritoryMask(celdas: Uint8List.fromList(celdas));

  void borrarTrazo(int slot) {
    final marca = trazoDe(slot);
    for (var i = 0; i < celdas.length; i++) {
      if (celdas[i] == marca) {
        celdas[i] = cubierta;
      }
    }
  }

  /// Cierra el trazo del jugador y revela la zona donde no está el jefe.
  /// Devuelve cuántas celdas interiores nuevas quedaron reveladas.
  int cerrarTrazo({
    required int slot,
    required int jefeX,
    required int jefeY,
  }) {
    final marca = trazoDe(slot);
    for (var i = 0; i < celdas.length; i++) {
      if (celdas[i] == marca) {
        celdas[i] = segura;
      }
    }

    final visto = Uint8List(celdas.length);
    final cola = <int>[];
    void intentar(int x, int y) {
      if (!dentro(x, y)) {
        return;
      }
      final i = indice(x, y);
      if (visto[i] == 1 || celdas[i] != cubierta) {
        return;
      }
      visto[i] = 1;
      cola.add(i);
    }

    if (esCubierta(jefeX, jefeY)) {
      intentar(jefeX, jefeY);
    } else {
      final cercano = celdaCubiertaCercana(jefeX, jefeY);
      if (cercano != null) {
        intentar(cercano.$1, cercano.$2);
      }
    }

    var cabeza = 0;
    while (cabeza < cola.length) {
      final i = cola[cabeza++];
      final x = i % columnas;
      final y = i ~/ columnas;
      intentar(x + 1, y);
      intentar(x - 1, y);
      intentar(x, y + 1);
      intentar(x, y - 1);
    }

    var ganadas = 0;
    for (var y = 1; y < filas - 1; y++) {
      for (var x = 1; x < columnas - 1; x++) {
        final i = indice(x, y);
        if (celdas[i] == cubierta && visto[i] == 0) {
          celdas[i] = segura;
          ganadas++;
        }
      }
    }
    return ganadas;
  }

  (int, int)? celdaCubiertaCercana(int x, int y) {
    for (var radio = 0; radio < columnas + filas; radio++) {
      for (var dy = -radio; dy <= radio; dy++) {
        for (var dx = -radio; dx <= radio; dx++) {
          if (dx.abs() != radio && dy.abs() != radio) {
            continue;
          }
          final nx = x + dx;
          final ny = y + dy;
          if (esCubierta(nx, ny)) {
            return (nx, ny);
          }
        }
      }
    }
    return null;
  }

  (int, int)? celdaSeguraCercana(int x, int y) {
    for (var radio = 0; radio < columnas + filas; radio++) {
      for (var dy = -radio; dy <= radio; dy++) {
        for (var dx = -radio; dx <= radio; dx++) {
          if (dx.abs() != radio && dy.abs() != radio) {
            continue;
          }
          final nx = x + dx;
          final ny = y + dy;
          if (esSegura(nx, ny)) {
            return (nx, ny);
          }
        }
      }
    }
    return null;
  }

  (int, int)? celdaBordePendienteCercana(int x, int y) {
    for (var radio = 0; radio < columnas + filas; radio++) {
      for (var dy = -radio; dy <= radio; dy++) {
        for (var dx = -radio; dx <= radio; dx++) {
          if (dx.abs() != radio && dy.abs() != radio) {
            continue;
          }
          final nx = x + dx;
          final ny = y + dy;
          if (esBordePendiente(nx, ny)) {
            return (nx, ny);
          }
        }
      }
    }
    return null;
  }

  double porcentajeRevelado() {
    var reveladas = 0;
    var total = 0;
    for (var y = 1; y < filas - 1; y++) {
      for (var x = 1; x < columnas - 1; x++) {
        total++;
        if (en(x, y) == segura) {
          reveladas++;
        }
      }
    }
    if (total == 0) {
      return 0;
    }
    return reveladas * 100 / total;
  }

  Uint8List bytes() => Uint8List.fromList(celdas);
}
