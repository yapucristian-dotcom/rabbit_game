import 'dart:async';

import 'package:flame_audio/flame_audio.dart';

import '../../core/models/game_state.dart';
import '../../core/models/match_mode.dart';
import '../assets/game_assets.dart';
import 'audio_settings.dart';

class SfxController {
  GameState? _anterior;
  bool _bgm = false;

  Future<void> preparar({required bool comoPaquete}) async {
    FlameAudio.audioCache.prefix =
        comoPaquete ? GameAssets.audioPrefix : 'assets/audio/';
    try {
      await FlameAudio.audioCache.loadAll([
        GameAssets.sfxTap,
        GameAssets.sfxCaptura,
        GameAssets.sfxItem,
        GameAssets.sfxGolpe,
        GameAssets.sfxGanar,
        GameAssets.sfxPerder,
        GameAssets.bgm,
      ]);
    } catch (_) {}
  }

  Future<void> iniciarMusica() async {
    if (_bgm || AudioSettings.instance.muted) {
      return;
    }
    _bgm = true;
    try {
      await FlameAudio.bgm.play(GameAssets.bgm, volume: 0.35);
    } catch (_) {
      _bgm = false;
    }
  }

  Future<void> detenerMusica() async {
    _bgm = false;
    try {
      await FlameAudio.bgm.stop();
    } catch (_) {}
  }

  void mirar(GameState estado) {
    final previo = _anterior;
    _anterior = estado.copia();
    if (previo == null || AudioSettings.instance.muted) {
      return;
    }
    if (estado.capturas > previo.capturas) {
      _tocar(GameAssets.sfxCaptura);
    }
    if (estado.items.length < previo.items.length) {
      _tocar(GameAssets.sfxItem);
    }
    if (perdioVida(previo, estado)) {
      _tocar(GameAssets.sfxGolpe, volume: 1);
    }
    if (estado.fase != previo.fase && estado.fase == FasePartida.victoria) {
      _tocar(GameAssets.sfxGanar);
    }
    if (estado.fase != previo.fase && estado.fase == FasePartida.derrota) {
      _tocar(GameAssets.sfxPerder);
    }
  }

  /// True si algún conejo tiene menos vidas que en el estado anterior.
  static bool perdioVida(GameState previo, GameState estado) {
    for (final jugador in estado.jugadores) {
      for (final anterior in previo.jugadores) {
        if (anterior.slot == jugador.slot && jugador.vidas < anterior.vidas) {
          return true;
        }
      }
    }
    return false;
  }

  void tocarTap() => _tocar(GameAssets.sfxTap);

  void _tocar(String archivo, {double volume = 0.7}) {
    if (AudioSettings.instance.muted) {
      return;
    }
    try {
      unawaited(FlameAudio.play(archivo, volume: volume));
    } catch (_) {}
  }
}
