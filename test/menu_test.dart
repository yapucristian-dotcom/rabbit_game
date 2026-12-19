import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_panic/app.dart';

void main() {
  testWidgets('El menú de Rabbit Panic muestra Jugar', (tester) async {
    await tester.pumpWidget(const RabbitApp());
    expect(find.text('Rabbit Panic'), findsOneWidget);
    expect(find.text('JUGAR'), findsOneWidget);
    expect(find.text('CÓMO SE JUEGA'), findsOneWidget);

    await tester.tap(find.text('JUGAR'));
    await tester.pumpAndSettle();
    expect(find.text('Partida local'), findsOneWidget);
    expect(find.text('EMPEZAR'), findsOneWidget);
  });
}
