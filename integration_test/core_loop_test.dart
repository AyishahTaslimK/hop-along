import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/moves/domain/moves.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/pump_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tap Go shows the first move card', (tester) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    final saved = jsonDecode(fakes.store.text!) as Map<String, dynamic>;
    final firstId =
        ((saved['sessions'] as List).single['moves'] as List).first['moveId']
            as String;
    expect(find.text(moveById(firstId).prompt), findsOneWidget);
  });

  testWidgets("finish five moves and see a new sticker", (tester) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text("Go"));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text("Start"));
      await tester.pump();
      fakes.clock.advance(const Duration(seconds: 20));
      fakes.ticker.fire();
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining("You got the"), findsOneWidget);
    await tester.tap(find.text("Bye"));
    await tester.pumpAndSettle();
    expect(find.text("1"), findsOneWidget);
  });
}
