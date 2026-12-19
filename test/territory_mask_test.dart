import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/config/game_config.dart';
import 'package:rabbit_panic/core/models/territory_mask.dart';

void main() {
  test('El borde empieza seguro y el interior cubierto', () {
    final mascara = TerritoryMask();
    expect(mascara.esSegura(0, 0), isTrue);
    expect(mascara.esCubierta(10, 10), isTrue);
    expect(mascara.porcentajeRevelado(), 0);
  });

  test('Cerrar un trazo revela el lado sin el jefe', () {
    final mascara = TerritoryMask();
    for (var y = 1; y <= 10; y++) {
      mascara.poner(10, y, mascara.trazoDe(0));
      mascara.poner(20, y, mascara.trazoDe(0));
    }
    for (var x = 10; x <= 20; x++) {
      mascara.poner(x, 10, mascara.trazoDe(0));
    }
    final ganadas = mascara.cerrarTrazo(slot: 0, jefeX: 40, jefeY: 40);
    expect(ganadas, greaterThan(0));
    expect(mascara.esSegura(15, 5), isTrue);
    expect(mascara.esCubierta(40, 40), isTrue);
    expect(mascara.porcentajeRevelado(), greaterThan(0));
  });

  test('Dos jugadores pueden cerrar trazos distintos', () {
    final mascara = TerritoryMask();
    for (var y = 1; y <= 8; y++) {
      mascara.poner(8, y, mascara.trazoDe(0));
      mascara.poner(16, y, mascara.trazoDe(0));
    }
    for (var x = 8; x <= 16; x++) {
      mascara.poner(x, 8, mascara.trazoDe(0));
    }
    mascara.cerrarTrazo(slot: 0, jefeX: 40, jefeY: 50);
    for (var y = GameConfig.filas - 2; y >= GameConfig.filas - 9; y--) {
      mascara.poner(24, y, mascara.trazoDe(1));
      mascara.poner(32, y, mascara.trazoDe(1));
    }
    for (var x = 24; x <= 32; x++) {
      mascara.poner(x, GameConfig.filas - 9, mascara.trazoDe(1));
    }
    final ganadas = mascara.cerrarTrazo(slot: 1, jefeX: 40, jefeY: 50);
    expect(ganadas, greaterThan(0));
    expect(mascara.esCubierta(40, 50), isTrue);
  });
}
