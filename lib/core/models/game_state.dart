import 'dart:convert';

import '../../config/game_config.dart';
import 'enemy_state.dart';
import 'item_state.dart';
import 'match_mode.dart';
import 'player_state.dart';
import 'territory_mask.dart';

class GameState {
  GameState({
    required this.mascara,
    required this.jugadores,
    required this.enemigos,
    required this.items,
    required this.modo,
    this.fase = FasePartida.jugando,
    this.tick = 0,
    this.semilla = 1,
    this.congeladoHasta = 0,
    this.pausado = false,
    this.capturas = 0,
    List<int>? ultimoSeq,
  }) : ultimoSeq = ultimoSeq ?? List<int>.filled(GameConfig.maxJugadores, 0);

  TerritoryMask mascara;
  List<PlayerState> jugadores;
  List<EnemyState> enemigos;
  List<ItemState> items;
  MatchMode modo;
  FasePartida fase;
  int tick;
  int semilla;
  int congeladoHasta;
  bool pausado;
  int capturas;
  List<int> ultimoSeq;

  double get porcentaje => mascara.porcentajeRevelado();

  int get segundosRestantes {
    final usados = tick ~/ GameConfig.ticksPorSegundo;
    final queda = GameConfig.segundosPartida - usados;
    return queda < 0 ? 0 : queda;
  }

  bool get enemigosCongelados => tick < congeladoHasta;

  GameState copia() {
    return GameState(
      mascara: mascara.copia(),
      jugadores: [for (final jugador in jugadores) jugador.copia()],
      enemigos: [for (final enemigo in enemigos) enemigo.copia()],
      items: [for (final item in items) item.copia()],
      modo: modo,
      fase: fase,
      tick: tick,
      semilla: semilla,
      congeladoHasta: congeladoHasta,
      pausado: pausado,
      capturas: capturas,
      ultimoSeq: [...ultimoSeq],
    );
  }

  Map<String, Object?> toJson() => {
        'mascara': base64Encode(mascara.bytes()),
        'jugadores': [for (final jugador in jugadores) jugador.toJson()],
        'enemigos': [for (final enemigo in enemigos) enemigo.toJson()],
        'items': [for (final item in items) item.toJson()],
        'modo': modo.name,
        'fase': fase.name,
        'tick': tick,
        'semilla': semilla,
        'congelado_hasta': congeladoHasta,
        'pausado': pausado,
        'capturas': capturas,
        'ultimo_seq': ultimoSeq,
      };

  factory GameState.fromJson(Map<String, dynamic> json) {
    final crudo = base64Decode(json['mascara'] as String? ?? '');
    return GameState(
      mascara: TerritoryMask(celdas: crudo),
      jugadores: [
        for (final item in (json['jugadores'] as List? ?? const []))
          PlayerState.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
      enemigos: [
        for (final item in (json['enemigos'] as List? ?? const []))
          EnemyState.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
      items: [
        for (final item in (json['items'] as List? ?? const []))
          ItemState.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
      modo: MatchMode.values.firstWhere(
        (item) => item.name == json['modo'],
        orElse: () => MatchMode.cooperativo,
      ),
      fase: FasePartida.values.firstWhere(
        (item) => item.name == json['fase'],
        orElse: () => FasePartida.jugando,
      ),
      tick: json['tick'] as int? ?? 0,
      semilla: json['semilla'] as int? ?? 1,
      congeladoHasta: json['congelado_hasta'] as int? ?? 0,
      pausado: json['pausado'] == true,
      capturas: json['capturas'] as int? ?? 0,
      ultimoSeq: [
        for (final item in (json['ultimo_seq'] as List? ?? const [])) item as int,
      ],
    );
  }
}
