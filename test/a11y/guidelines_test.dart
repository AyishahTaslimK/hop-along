import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/parent/ui/parent_gate_sheet.dart';
import 'package:hop_along/features/parent/ui/parent_screen.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

import '../helpers/pump_app.dart';

/// S-016: every screen meets the Flutter accessibility guidelines, in light
/// and dark, at 1x and 2x text.
typedef _Setup = Future<void> Function(WidgetTester tester, Brightness b);

Future<void> _hold(WidgetTester tester) async {
  final g = await tester.startGesture(
    tester.getCenter(find.byKey(holdButtonKey)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 3100));
  await g.up();
  await tester.pumpAndSettle();
}

Future<void> _go(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Go'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Go'));
  await tester.pumpAndSettle();
}

final _doneDoc = ProgressDoc(
  sessions: [
    for (final id in ['a', 'b'])
      Session(
        id: id,
        localDate: '2026-12-02',
        moves: const [SessionMove('frog', MoveResult.done)],
        finishedAt: '2026-12-02T08:00:00',
      ),
  ],
);

final Map<String, _Setup> _screens = {
  'home': (t, b) => pumpHopApp(t, brightness: b),
  'home, resting': (t, b) => pumpHopApp(t, brightness: b, doc: _doneDoc),
  'safety note': (t, b) => pumpHopApp(t, brightness: b, firstRun: true),
  'gate, hold': (t, b) async {
    await pumpHopApp(t, brightness: b);
    await t.tap(find.text('Grown-ups'));
    await t.pumpAndSettle();
  },
  'gate, sum': (t, b) async {
    await pumpHopApp(t, brightness: b);
    await t.tap(find.text('Grown-ups'));
    await t.pumpAndSettle();
    await _hold(t);
  },
  'grown-ups': (t, b) async {
    await pumpHopApp(t, brightness: b);
    await t.tap(find.text('Grown-ups'));
    await t.pumpAndSettle();
    await _hold(t);
    final m = RegExp(r'What is (\d+) \+ (\d+)\?')
        .firstMatch((t.widget(find.textContaining('What is')) as Text).data!)!;
    final answer = int.parse(m.group(1)!) + int.parse(m.group(2)!);
    for (final d in '$answer'.split('')) {
      await t.tap(find.byKey(ValueKey('key-$d')));
      await t.pump();
    }
    await t.tap(find.text('Check'));
    await t.pumpAndSettle();
    expect(find.byType(ParentScreen), findsOneWidget);
  },
  'stickers, empty': (t, b) => pumpHopApp(t, brightness: b, path: '/stickers'),
  'stickers, some': (t, b) => pumpHopApp(
    t,
    brightness: b,
    path: '/stickers',
    doc: const ProgressDoc(
      stickers: [Sticker('frog', '2026-12-01'), Sticker('owl', '2026-12-01')],
    ),
  ),
  'move card': (t, b) async {
    await pumpHopApp(t, brightness: b);
    await _go(t);
  },
  'move card, running': (t, b) async {
    await pumpHopApp(t, brightness: b);
    await _go(t);
    await t.tap(find.text('Start'));
    await t.pump(const Duration(seconds: 1));
  },
  'all done': (t, b) =>
      pumpHopApp(t, brightness: b, path: '/debug/done/earned'),
  'all done, complete': (t, b) =>
      pumpHopApp(t, brightness: b, path: '/debug/done/complete'),
};

void main() {
  for (final scale in [1.0, 2.0]) {
    for (final b in Brightness.values) {
      for (final e in _screens.entries) {
        testWidgets('every screen meets the guidelines: ${e.key}, '
            '${b.name}, ${scale}x text', (tester) async {
          final handle = tester.ensureSemantics();
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await e.value(tester, b);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  }
}
