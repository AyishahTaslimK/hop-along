// Review M1 (R1): Stop during the 2 s "Well done" window does not hold the
// session. Skipped so the suite stays green; the fix removes the skip.
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import 'package:hop_along/features/session/ui/move_card_screen.dart'
    show stopAlertKey;

import '../helpers/pump_app.dart';

Future<void> finishMove(WidgetTester tester, Fakes fakes) async {
  await tester.tap(find.text('Start'));
  await tester.pump();
  fakes.clock.advance(const Duration(seconds: 20));
  fakes.ticker.fire();
  await tester.pump();
}

void main() {
  _more();
  testWidgets('R1: Stop after the last move ends gives no sticker', (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await finishMove(tester, fakes);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }
    await finishMove(tester, fakes);
    expect(find.text('Well done'), findsOneWidget);
    // A grown-up taps Stop while "Well done" shows.
    await tester.tap(
      find.descendant(of: find.byType(Scaffold), matching: find.text('Stop')),
    );
    await tester.pump();
    expect(find.text("Stop today's moves?"), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    // The alert must still be up, waiting for the grown-up.
    expect(find.text("Stop today's moves?"), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byKey(stopAlertKey),
        matching: find.text('Stop'),
      ),
    );
    await tester.pumpAndSettle();
    expect(fakes.store.text, isNot(contains('"stickers":[{')));
    expect(fakes.store.text, contains('"finishedAt":null'));
  });

  testWidgets('R1: Stop alert holds the next card back', (tester) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await finishMove(tester, fakes);
    await tester.tap(
      find.descendant(of: find.byType(Scaffold), matching: find.text('Stop')),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    // No new prompt is spoken while the alert is open.
    expect(fakes.speech.spoken, hasLength(1));
  });
}

void _more() {
  testWidgets('R1: Keep moving lets Well done go on to the next card', (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await finishMove(tester, fakes);
    await tester.tap(
      find.descendant(of: find.byType(Scaffold), matching: find.text('Stop')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep moving'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(fakes.speech.spoken, hasLength(2));
  });

  testWidgets('R16: background holds Well done, resume lets it go on', (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await finishMove(tester, fakes);
    final b = tester.binding;
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump(const Duration(seconds: 3));
    expect(fakes.speech.spoken, hasLength(1));
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    b.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(fakes.speech.spoken, hasLength(2));
  });
}
