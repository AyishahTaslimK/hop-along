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
}
