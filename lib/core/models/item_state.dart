import 'match_mode.dart';

class ItemState {
  ItemState({
    required this.tipo,
    required this.x,
    required this.y,
  });

  final TipoItem tipo;
  int x;
  int y;

  ItemState copia() => ItemState(tipo: tipo, x: x, y: y);

  Map<String, Object?> toJson() => {
        'tipo': tipo.name,
        'x': x,
        'y': y,
      };

  factory ItemState.fromJson(Map<String, dynamic> json) {
    return ItemState(
      tipo: TipoItem.values.firstWhere(
        (item) => item.name == json['tipo'],
        orElse: () => TipoItem.zanahoria,
      ),
      x: json['x'] as int? ?? 1,
      y: json['y'] as int? ?? 1,
    );
  }
}
