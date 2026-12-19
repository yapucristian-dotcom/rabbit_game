class GameAssets {
  GameAssets._();

  static const sprites = 'assets/sprites/';
  static const items = 'assets/items/';
  static const stages = 'assets/stages/';

  static String conejo(int slot) => '${sprites}player_bunny_p${slot + 1}.png';
  static const jefe = '${sprites}boss_cat.png';
  static const flotante = '${sprites}enemy_cat_float.png';
  static const chispa = '${sprites}enemy_cat_spark.png';
  static const zanahoria = '${items}item_carrot_speed.png';
  static const corazon = '${items}item_heart_life.png';
  static const reloj = '${items}item_clock_freeze.png';
  static const estrella = '${items}item_star_shield.png';
  static const tapa = '${stages}cover_stage1.png';
  static const revelado = '${stages}reveal_stage1.png';

  static const audioPrefix = 'packages/rabbit_panic/assets/audio/';
  static const sfxTap = 'sfx_tap.wav';
  static const sfxCaptura = 'sfx_captura.wav';
  static const sfxItem = 'sfx_item.wav';
  static const sfxGolpe = 'sfx_golpe.wav';
  static const sfxGanar = 'sfx_ganar.wav';
  static const sfxPerder = 'sfx_perder.wav';
  static const bgm = 'bgm_lofi.mp3';
}
