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
    for (var i = 0; i < estado.jugadores.length && i < previo.jugadores.length; i++) {
      if (estado.jugadores[i].vidas < previo.jugadores[i].vidas) {
        _tocar(GameAssets.sfxGolpe);
      }
    }
    if (estado.fase != previo.fase && estado.fase == FasePartida.victoria) {
      _tocar(GameAssets.sfxGanar);
    }
    if (estado.fase != previo.fase && estado.fase == FasePartida.derrota) {
      _tocar(GameAssets.sfxPerder);
    }
  }

  void tocarTap() => _tocar(GameAssets.sfxTap);

  void _tocar(String archivo) {
    if (AudioSettings.instance.muted) {
      return;
    }
    FlameAudio.play(archivo, volume: 0.7);
  }
}
