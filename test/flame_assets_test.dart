import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/core/session/local_game_session.dart';
import 'package:rabbit_panic/game/rabbit_flame_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Carga los sprites y el escenario del nivel 1', () async {
    final juego = RabbitFlameGame(
      LocalGameSession(asientos: const [AsientoPartida(slot: 0)]),
    );
    await juego.onLoad();
  });
}
