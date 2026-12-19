import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/game/assets/game_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('La música de fondo está en los assets', () async {
    final datos = await rootBundle.load('assets/audio/${GameAssets.bgm}');
    expect(GameAssets.bgm, 'bgm_lofi.mp3');
    expect(datos.lengthInBytes, greaterThan(1000000));
  });
}
