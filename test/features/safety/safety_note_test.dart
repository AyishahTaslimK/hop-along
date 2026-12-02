import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:hop_along/features/session/ui/move_card_screen.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows on first launch only until OK', (tester) async {
    final fakes = await pumpHopApp(tester, firstRun: true);
    expect(find.text('Before you start'), findsOneWidget);
    expect(find.text('Clear a space.'), findsOneWidget);
    expect(find.text('Prop the phone up.'), findsOneWidget);
    expect(find.text('Stay nearby.'), findsOneWidget);
    expect(
      find.text(
        'Every move is safe on a hard floor with bare feet or socks with grip.',
      ),
      findsOneWidget,
    );
    expect(jsonDecode(fakes.store.text!)['settings']['safetyNoteSeen'], false);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsNothing);
    expect(jsonDecode(fakes.store.text!)['settings']['safetyNoteSeen'], true);

    // A relaunch with what was saved: no note.
    final saved = ProgressDoc.fromJson(
      jsonDecode(fakes.store.text!) as Map<String, dynamic>,
    );
    await tester.pumpWidget(const SizedBox());
    await pumpHopApp(tester, doc: saved, firstRun: true);
    expect(find.text('Before you start'), findsNothing);
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('Go is not reachable before OK', (tester) async {
    await pumpHopApp(tester, firstRun: true);
    // Scrim tap does nothing.
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsOneWidget);
    // Swipe down does nothing.
    await tester.fling(
      find.text('Before you start'),
      const Offset(0, 400),
      2000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsOneWidget);
    // System back does nothing.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsOneWidget);
    // Go sits behind the scrim.
    await tester.tap(find.text('Go'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(MoveCardScreen), findsNothing);
    expect(find.text('Before you start'), findsOneWidget);
    // Two quick taps on OK close it once.
    await tester.tap(find.text('OK'));
    await tester.tap(find.text('OK'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsNothing);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(find.byType(MoveCardScreen), findsOneWidget);
  });

  testWidgets('from Grown-ups it can be dismissed', (tester) async {
    final fakes = await pumpHopApp(tester);
    expect(find.text('Before you start'), findsNothing);
    unawaited(GoRouter.of(tester.element(find.text('Go'))).push('/parent'));
    await tester.pumpAndSettle();
    for (final how in ['ok', 'scrim', 'swipe', 'back']) {
      await tester.tap(find.text('Read the safety note'));
      await tester.pumpAndSettle();
      expect(find.text('Before you start'), findsOneWidget, reason: how);
      switch (how) {
        case 'ok':
          await tester.tap(find.text('OK'));
        case 'scrim':
          await tester.tapAt(const Offset(195, 40));
        case 'swipe':
          await tester.fling(
            find.text('Before you start'),
            const Offset(0, 400),
            2000,
          );
        case 'back':
          await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      expect(find.text('Before you start'), findsNothing, reason: how);
    }
    expect(jsonDecode(fakes.store.text!)['settings']['safetyNoteSeen'], true);
  });

  testWidgets('at 2x text OK stays pinned and the sheet scrolls', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpHopApp(tester, firstRun: true);
    expect(tester.takeException(), isNull);
    final ok = tester.getRect(find.text('OK'));
    expect(ok.bottom, lessThanOrEqualTo(844));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsNothing);
  });
}
