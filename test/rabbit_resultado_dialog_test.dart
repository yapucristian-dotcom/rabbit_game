import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/core/models/enemy_state.dart';
import 'package:rabbit_panic/core/models/game_state.dart';
import 'package:rabbit_panic/core/models/match_mode.dart';
import 'package:rabbit_panic/core/models/player_state.dart';
import 'package:rabbit_panic/core/models/territory_mask.dart';
import 'package:rabbit_panic/screens/rabbit_resultado_dialog.dart';

GameState _estado({
  required FasePartida fase,
  MatchMode modo = MatchMode.cooperativo,
}) {
  return GameState(
    mascara: TerritoryMask(),
    jugadores: [
      PlayerState(slot: 0, x: 10, y: 10, vidas: 3, porcentaje: 42),
      PlayerState(slot: 1, x: 20, y: 20, vidas: 2, porcentaje: 38),
    ],
    enemigos: [
      EnemyState(tipo: TipoEnemigo.jefe, x: 30, y: 50, dx: 1, dy: 1),
    ],
    items: const [],
    modo: modo,
    fase: fase,
  );
}

void main() {
  testWidgets('La tarjeta de fin muestra el puntaje y vuelve a la sala', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var cierres = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RabbitResultadoDialog.desdeEstado(
            estado: _estado(fase: FasePartida.victoria),
            textoBoton: 'Regresar a la sala',
            nombres: const ['ana', 'luis'],
            alCerrar: () => cierres++,
          ),
        ),
      ),
    );

    expect(find.text('¡VICTORIA!'), findsOneWidget);
    expect(find.text('PUNTAJE'), findsOneWidget);
    expect(find.text('ana'), findsOneWidget);
    expect(find.text('luis'), findsOneWidget);
    expect(find.text('Regresar a la sala'), findsOneWidget);

    await tester.tap(find.text('Regresar a la sala'));
    await tester.pump();
    expect(cierres, 1);
  });

  testWidgets('En competitivo anuncia al ganador', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RabbitResultadoDialog.desdeEstado(
            estado: _estado(fase: FasePartida.victoria, modo: MatchMode.competitivo),
            textoBoton: 'Regresar a la sala',
            nombres: const ['ana', 'luis'],
            slotLocal: 1,
            alCerrar: () {},
          ),
        ),
      ),
    );

    expect(find.text('FIN DE PARTIDA'), findsOneWidget);
    expect(find.textContaining('Ganó ana'), findsOneWidget);
  });
}
