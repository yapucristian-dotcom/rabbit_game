import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/core/models/match_mode.dart';
import 'package:rabbit_panic/screens/game_screen.dart';

void main() {
  testWidgets('Las flechas son grandes y avisan la dirección', (tester) async {
    final toques = <Direccion>[];
    final hapticos = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          hapticos.add('${call.arguments}');
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PadDireccion(onDir: toques.add),
        ),
      ),
    );

    final arriba = tester.getSize(find.widgetWithIcon(IconButton, Icons.keyboard_arrow_up_rounded));
    expect(arriba.width, greaterThanOrEqualTo(68));
    expect(arriba.height, greaterThanOrEqualTo(68));

    await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded));
    await tester.tap(find.byIcon(Icons.keyboard_arrow_left_rounded));
    await tester.pump();

    expect(toques, [Direccion.arriba, Direccion.izquierda]);
    expect(hapticos, isNotEmpty);
  });
}
