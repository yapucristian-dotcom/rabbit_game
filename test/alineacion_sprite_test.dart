import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/config/game_config.dart';
import 'package:rabbit_panic/game/rabbit_flame_game.dart';

void main() {
  test('Los pies del conejo caen en el centro de su celda y del trazo', () {
    const ancho = 360.0;
    const alto = 640.0;
    final area = RabbitFlameGame.campo(ancho, alto);
    final celdaW = area.width / GameConfig.columnas;
    final celdaH = area.height / GameConfig.filas;

    for (final punto in [(36, 127), (36, 0), (0, 64), (71, 64), (36, 120)]) {
      final rect = RabbitFlameGame.rectanguloSprite(
        x: punto.$1,
        y: punto.$2,
        ancho: ancho,
        alto: alto,
        escala: GameConfig.escalaConejo,
        piesEnCelda: true,
      );
      expect(rect.center.dx, closeTo(area.left + (punto.$1 + 0.5) * celdaW, 0.01));
      expect(rect.bottom, closeTo(area.top + (punto.$2 + 0.5) * celdaH, 0.01));
    }
  });

  test('El conejo del borde superior queda dentro del tablero', () {
    const ancho = 360.0;
    const alto = 640.0;
    final rect = RabbitFlameGame.rectanguloSprite(
      x: 36,
      y: 0,
      ancho: ancho,
      alto: alto,
      escala: GameConfig.escalaConejo,
      piesEnCelda: true,
    );
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(alto));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(ancho));
  });
}
