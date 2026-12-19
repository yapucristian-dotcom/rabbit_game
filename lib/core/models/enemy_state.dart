import 'match_mode.dart';

class EnemyState {
  EnemyState({
    required this.tipo,
    required this.x,
    required this.y,
    this.dx = 1,
    this.dy = 1,
    int? mira,
  }) : mira = mira ?? (dx < 0 ? -1 : 1);

  final TipoEnemigo tipo;
  int x;
  int y;
  int dx;
  int dy;

  /// 1 mira a la derecha, -1 a la izquierda. Se conserva al subir o bajar.
  int mira;

  void mirarSegunPaso() {
    if (dx != 0) {
      mira = dx < 0 ? -1 : 1;
    }
  }

  EnemyState copia() => EnemyState(tipo: tipo, x: x, y: y, dx: dx, dy: dy, mira: mira);

  Map<String, Object?> toJson() => {
        'tipo': tipo.name,
        'x': x,
        'y': y,
        'dx': dx,
        'dy': dy,
        'mira': mira,
      };

  factory EnemyState.fromJson(Map<String, dynamic> json) {
    final dx = json['dx'] as int? ?? 1;
    return EnemyState(
      tipo: TipoEnemigo.values.firstWhere(
        (item) => item.name == json['tipo'],
        orElse: () => TipoEnemigo.flotante,
      ),
      x: json['x'] as int? ?? 1,
      y: json['y'] as int? ?? 1,
      dx: dx,
      dy: json['dy'] as int? ?? 1,
      mira: json['mira'] as int? ?? (dx < 0 ? -1 : 1),
    );
  }
}
