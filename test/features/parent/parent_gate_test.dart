import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/parent/ui/parent_gate_sheet.dart';
import 'package:hop_along/features/parent/ui/parent_screen.dart';

import '../../helpers/pump_app.dart';

final _sumText = find.textContaining('What is');

int _answer(WidgetTester tester) {
  final m = RegExp(r'What is (\d+) \+ (\d+)\?')
      .firstMatch((tester.widget(_sumText) as Text).data!)!;
  return int.parse(m.group(1)!) + int.parse(m.group(2)!);
}

Future<void> _openGate(WidgetTester tester) async {
  await tester.tap(find.text('Grown-ups'));
  await tester.pumpAndSettle();
  expect(find.text('For grown-ups'), findsOneWidget);
}

Future<void> _holdThrough(WidgetTester tester) async {
  final g = await tester.startGesture(
    tester.getCenter(find.byKey(holdButtonKey)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 3100));
  await g.up();
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, int n) async {
  for (final d in '$n'.split('')) {
    await tester.tap(find.byKey(ValueKey('key-$d')));
    await tester.pump();
  }
}

void main() {
  testWidgets('releasing early does not open the sum', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHopApp(tester);
    await _openGate(tester);
    expect(find.text('Press and hold for 3 seconds'), findsWidgets);
    expect(find.text('Keep holding for 3 seconds.'), findsNothing);
    final g = await tester.startGesture(
      tester.getCenter(find.byKey(holdButtonKey)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await g.up();
    await tester.pumpAndSettle();
    expect(find.text('Keep holding for 3 seconds.'), findsOneWidget);
    expect(_sumText, findsNothing);
    // The hold can be tried again and still needs the full 3 s.
    final g2 = await tester.startGesture(
      tester.getCenter(find.byKey(holdButtonKey)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2900));
    expect(_sumText, findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_sumText, findsOneWidget);
    await g2.up();
    handle.dispose();
  });

  testWidgets('wrong answer gives a new sum, right answer opens Grown-ups', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHopApp(tester);
    await _openGate(tester);
    await _holdThrough(tester);
    expect(_sumText, findsOneWidget);
    expect(find.text('Check'), findsOneWidget);
    // An empty answer does nothing.
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite. Try this one.'), findsNothing);

    final first = (tester.widget(_sumText) as Text).data;
    await _type(tester, _answer(tester) + 1);
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite. Try this one.'), findsOneWidget);
    expect((tester.widget(_sumText) as Text).data, isNot(first));
    expect(find.byType(ParentScreen), findsNothing);

    // Delete takes a digit back.
    await _type(tester, 5);
    await tester.tap(find.bySemanticsLabel('Delete'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Delete'));
    await tester.pump();

    await _type(tester, _answer(tester));
    await tester.tap(find.text('Check'));
    await tester.tap(find.text('Check'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('For grown-ups'), findsNothing);
    expect(find.byType(ParentScreen), findsOneWidget);
    expect(find.text('Grown-ups'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('close, swipe and back close the gate', (tester) async {
    await pumpHopApp(tester);
    for (final how in ['close', 'swipe', 'back']) {
      await _openGate(tester);
      switch (how) {
        case 'close':
          await tester.tap(find.text('Close'));
        case 'swipe':
          await tester.fling(
            find.text('For grown-ups'),
            const Offset(0, 500),
            2000,
          );
        case 'back':
          await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      expect(find.text('For grown-ups'), findsNothing, reason: how);
      expect(find.byType(ParentScreen), findsNothing, reason: how);
    }
    // After the sum shows, Close still works.
    await _openGate(tester);
    await _holdThrough(tester);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('For grown-ups'), findsNothing);
  });

  testWidgets('a screen reader long press takes the same 3 s hold', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHopApp(tester);
    await _openGate(tester);
    tester.semantics.longPress(
      find.semantics.byLabel('Press and hold for 3 seconds'),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    expect(_sumText, findsNothing, reason: 'no sum after 1.5 s');
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();
    expect(_sumText, findsOneWidget);
    handle.dispose();
  });

  testWidgets('Grown-ups screen has its words', (tester) async {
    await pumpHopApp(tester);
    await _openGate(tester);
    await _holdThrough(tester);
    await _type(tester, _answer(tester));
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    for (final w in [
      'Space',
      "Today's moves",
      'Sound',
      'Safety',
      'Progress',
      'Read the safety note',
      'No data leaves this phone. No accounts, no ads.',
    ]) {
      await tester.scrollUntilVisible(find.text(w), 100);
      expect(find.text(w), findsOneWidget, reason: w);
    }
    // System back returns home.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ParentScreen), findsNothing);
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('at 2x text the gate and Grown-ups screen do not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpHopApp(tester);
    await tester.ensureVisible(find.text('Grown-ups'));
    await _openGate(tester);
    await _holdThrough(tester);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Check'));
    await _type(tester, _answer(tester));
    await tester.ensureVisible(find.text('Check'));
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('R6: a second finger does not restart or end the hold', (
    tester,
  ) async {
    await pumpHopApp(tester);
    await _openGate(tester);
    final c = tester.getCenter(find.byKey(holdButtonKey));
    final g1 = await tester.startGesture(c, pointer: 1);
    await tester.pump(const Duration(seconds: 1));
    final g2 = await tester.startGesture(c + const Offset(5, 0), pointer: 2);
    await tester.pump(const Duration(seconds: 1));
    await g2.up();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    // The first finger kept holding the whole time: 3 s passed.
    expect(_sumText, findsOneWidget);
    await g1.up();
    await tester.pumpAndSettle();
  });

  testWidgets('R6: sliding off the button ends the hold', (tester) async {
    await pumpHopApp(tester);
    await _openGate(tester);
    final c = tester.getCenter(find.byKey(holdButtonKey));
    final g = await tester.startGesture(c);
    await tester.pump(const Duration(seconds: 1));
    await g.moveTo(c + const Offset(0, 200));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Keep holding for 3 seconds.'), findsOneWidget);
    expect(_sumText, findsNothing);
    await g.up();
    await tester.pumpAndSettle();
  });
}
