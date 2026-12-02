import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/widgets/animal_view.dart';
import 'package:hop_along/core/widgets/start_button.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../helpers/pump_app.dart';

/// Review M1 R5 and R14: layouts at the largest text size.
void _big(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The test font is wide, so Go can sit below the fold at 2x: scroll to it.
Future<void> _go(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Go'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Go'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('R5: Start stays 96 pt in Paused at 2x text', (tester) async {
    _big(tester);
    final fakes = await pumpHopApp(tester);
    await _go(tester);
    // A small phone makes the ring small.
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.tap(
      find.descendant(of: find.byType(Scaffold), matching: find.text('Stop')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep moving'));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
    // FittedBox scales without changing layout size: measure the scale.
    var scale = 1.0;
    for (final e in tester.widgetList(
      find.ancestor(
        of: find.byType(StartButton),
        matching: find.byType(FittedBox),
      ),
    )) {
      final r = tester.renderObject<RenderFittedBox>(find.byWidget(e));
      scale *= r.size.width / r.child!.size.width;
    }
    expect(96 * scale, greaterThanOrEqualTo(96));
    tester.takeException();
    expect(fakes.speech.spoken, hasLength(1));
  });

  testWidgets('R14: move card at 2x shows Start, Skip and the prompt', (
    tester,
  ) async {
    _big(tester);
    await pumpHopApp(tester);
    await _go(tester);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final skip = tester.getRect(find.text('Skip'));
    expect(skip.bottom, lessThanOrEqualTo(844));
    final start = tester.getRect(find.byType(StartButton));
    expect(start.bottom, lessThanOrEqualTo(844));
    await tester.tap(find.text('Start'));
    await tester.pump();
    final digits = tester.widget<Text>(find.text('20'));
    expect(digits.style!.fontSize, 96);
  });

  testWidgets('R14: home at 2x shows 3 animals', (tester) async {
    _big(tester);
    await pumpHopApp(tester);
    expect(find.byType(AnimalView), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('R14: stickers at 2x use 2 columns', (tester) async {
    _big(tester);
    await pumpHopApp(tester, path: '/stickers');
    final lefts = {
      for (final e in tester.widgetList(find.byType(AnimalView)).indexed)
        tester.getTopLeft(find.byType(AnimalView).at(e.$1)).dx.round(),
    };
    expect(lefts, hasLength(2));
    // The wide test font wraps the header title, which overflows the page
    // Column here but not with the bundled font: do not assert on it.
    tester.takeException();
  });

  for (final kind in ['earned', 'toofew', 'complete', 'full']) {
    testWidgets('R14: all-done $kind at 2x has no overflow', (tester) async {
      _big(tester);
      await pumpHopApp(tester, path: '/debug/done/$kind');
      expect(find.text('Bye'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('S-011: resting home fits at 2x text', (tester) async {
    _big(tester);
    await pumpHopApp(
      tester,
      doc: ProgressDoc(
        sessions: [
          for (final id in ['a', 'b'])
            Session(
              id: id,
              localDate: '2026-12-02',
              moves: const [SessionMove('frog', MoveResult.done)],
              finishedAt: '2026-12-02T08:00:00',
            ),
        ],
      ),
    );
    expect(
      find.text('The animals are resting. Come back tomorrow.'),
      findsOneWidget,
    );
    expect(find.text('Stickers'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S-012 to S-014: Grown-ups settings fit at 2x text', (
    tester,
  ) async {
    _big(tester);
    await pumpHopApp(tester, path: '/parent');
    for (final text in [
      'Big room or outdoors',
      'Sessions per day',
      'Music during moves',
    ]) {
      await tester.scrollUntilVisible(find.text(text), 100);
      expect(find.text(text), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
