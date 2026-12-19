import 'match_mode.dart';

class EnemyState {
  EnemyState({
    required this.tipo,
    required this.x,
    required this.y,
    this.dx = 1,
    this.dy = 1,
  });

  final TipoEnemigo tipo;
  int x;
  int y;
  int dx;
  int dy;

  EnemyState copia() => EnemyState(tipo: tipo, x: x, y: y, dx: dx, dy: dy);

  Map<String, Object?> toJson() => {
        'tipo': tipo.name,
        'x': x,
        'y': y,
        'dx': dx,
        'dy': dy,
      };

  factory EnemyState.fromJson(Map<String, dynamic> json) {
    return EnemyState(
      tipo: TipoEnemigo.values.firstWhere(
        (item) => item.name == json['tipo'],
        orElse: () => TipoEnemigo.flotante,
      ),
      x: json['x'] as int? ?? 1,
      y: json['y'] as int? ?? 1,
      dx: json['dx'] as int? ?? 1,
      dy: json['dy'] as int? ?? 1,
    );
  }
}
