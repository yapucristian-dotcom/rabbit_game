import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/config/game_config.dart';
import 'package:rabbit_panic/core/events/game_event.dart';
import 'package:rabbit_panic/core/session/local_game_session.dart';
import 'package:rabbit_panic/core/systems/collision_system.dart';
import 'package:rabbit_panic/core/systems/movement_system.dart';
import 'package:rabbit_panic/core/systems/territory_system.dart';
import 'package:rabbit_panic/game/assets/game_assets.dart';
import 'package:rabbit_panic/game/audio/sfx_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('La música de fondo está en los assets', () async {
    final datos = await rootBundle.load('assets/audio/${GameAssets.bgm}');
    expect(GameAssets.bgm, 'bgm_lofi.mp3');
    expect(datos.lengthInBytes, greaterThan(1000000));
  });

  test('El aviso de vida perdida está en los assets', () async {
    final datos = await rootBundle.load('assets/audio/${GameAssets.sfxGolpe}');
    expect(GameAssets.sfxGolpe, 'sfx_golpe.wav');
    expect(datos.lengthInBytes, greaterThan(4000));
  });

  test('Un gato que quita una vida dispara el aviso', () {
    final sesion = LocalGameSession(
      asientos: const [AsientoPartida(slot: 0)],
      semilla: 7,
    );
    final jugador = sesion.state.jugadores.first;
    final antes = sesion.state.copia();
    jugador.trazando = true;
    CollisionSystem(MovementSystem(TerritorySystem())).golpear(sesion.state, jugador);

    expect(jugador.vidas, GameConfig.vidasIniciales - 1);
    expect(SfxController.perdioVida(antes, sesion.state), isTrue);
    expect(SfxController.perdioVida(sesion.state, sesion.state.copia()), isFalse);
  });

  test('Un tick sin golpe no dispara el aviso de vida', () {
    final sesion = LocalGameSession(
      asientos: const [AsientoPartida(slot: 0)],
      semilla: 7,
    );
    final antes = sesion.state.copia();
    sesion.apply(const TickPartida());
    expect(SfxController.perdioVida(antes, sesion.state), isFalse);
  });
}
