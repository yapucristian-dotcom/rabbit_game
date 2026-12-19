import 'match_mode.dart';

class PlayerState {
  PlayerState({
    required this.slot,
    required this.x,
    required this.y,
    this.vidas = 3,
    this.direccion = Direccion.ninguna,
    this.trazando = false,
    this.vivo = true,
    this.esBot = false,
    this.porcentaje = 0,
    this.invulnerableHasta = 0,
    this.velocidadHasta = 0,
    this.escudoHasta = 0,
    this.pasosTrazo = 0,
  });

  final int slot;
  int x;
  int y;
  int vidas;
  Direccion direccion;
  bool trazando;
  bool vivo;
  bool esBot;
  double porcentaje;
  int invulnerableHasta;
  int velocidadHasta;
  int escudoHasta;
  int pasosTrazo;

  bool invulnerable(int tick) => tick < invulnerableHasta;
  bool rapido(int tick) => tick < velocidadHasta;
  bool conEscudo(int tick) => tick < escudoHasta;

  PlayerState copia() {
    return PlayerState(
      slot: slot,
      x: x,
      y: y,
      vidas: vidas,
      direccion: direccion,
      trazando: trazando,
      vivo: vivo,
      esBot: esBot,
      porcentaje: porcentaje,
      invulnerableHasta: invulnerableHasta,
      velocidadHasta: velocidadHasta,
      escudoHasta: escudoHasta,
      pasosTrazo: pasosTrazo,
    );
  }

  Map<String, Object?> toJson() => {
        'slot': slot,
        'x': x,
        'y': y,
        'vidas': vidas,
        'direccion': direccion.name,
        'trazando': trazando,
        'vivo': vivo,
        'es_bot': esBot,
        'porcentaje': porcentaje,
        'invulnerable_hasta': invulnerableHasta,
        'velocidad_hasta': velocidadHasta,
        'escudo_hasta': escudoHasta,
        'pasos_trazo': pasosTrazo,
      };

  factory PlayerState.fromJson(Map<String, dynamic> json) {
    return PlayerState(
      slot: json['slot'] as int? ?? 0,
      x: json['x'] as int? ?? 0,
      y: json['y'] as int? ?? 0,
      vidas: json['vidas'] as int? ?? 3,
      direccion: Direccion.values.firstWhere(
        (item) => item.name == json['direccion'],
        orElse: () => Direccion.ninguna,
      ),
      trazando: json['trazando'] == true,
      vivo: json['vivo'] != false,
      esBot: json['es_bot'] == true,
      porcentaje: (json['porcentaje'] as num?)?.toDouble() ?? 0,
      invulnerableHasta: json['invulnerable_hasta'] as int? ?? 0,
      velocidadHasta: json['velocidad_hasta'] as int? ?? 0,
      escudoHasta: json['escudo_hasta'] as int? ?? 0,
      pasosTrazo: json['pasos_trazo'] as int? ?? 0,
    );
  }
}
