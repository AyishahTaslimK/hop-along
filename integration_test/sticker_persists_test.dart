import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/providers.dart';
import 'package:hop_along/core/storage/json_file_store.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/pump_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sticker survives kill and relaunch', (tester) async {
    final dir = Directory.systemTemp.createTempSync('hop_e2e');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/hop_along.json');

    final fakes = await pumpHopApp(
      tester,
      overrides: [docStoreProvider.overrideWithValue(JsonFileStore(file))],
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Start'));
      await tester.pump();
      fakes.clock.advance(const Duration(seconds: 20));
      fakes.ticker.fire();
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('You got the'), findsOneWidget);

    // Kill: throw the whole app away, then start a fresh one on the same file.
    await tester.pumpWidget(const SizedBox());
    await pumpHopApp(
      tester,
      overrides: [docStoreProvider.overrideWithValue(JsonFileStore(file))],
    );
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.text('Stickers'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 30'), findsOneWidget);
  });
}
