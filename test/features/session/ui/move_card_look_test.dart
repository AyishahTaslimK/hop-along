import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/hop_theme.dart';
import 'package:hop_along/core/widgets/countdown_ring.dart';

import '../../../helpers/pump_app.dart';

Future<void> finishMove(WidgetTester tester, Fakes fakes) async {
  await tester.tap(find.text('Start'));
  await tester.pump();
  fakes.clock.advance(const Duration(seconds: 20));
  fakes.ticker.fire();
  await tester.pump();
}

void main() {
  testWidgets('R2: Finished ring is full sun colour and Well done pops', (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await finishMove(tester, fakes);
    final sun = tester.element(find.byType(CountdownRing)).tokens.sun;
    final ring = find.descendant(
      of: find.byType(CountdownRing),
      matching: find.byType(CustomPaint),
    );
    expect(
      tester.renderObject(ring.first),
      paints
        ..arc()
        ..arc(color: sun),
    );
    // The text starts smaller and pops to full size.
    final pop = find.ancestor(
      of: find.text('Well done'),
      matching: find.byType(ScaleTransition),
    );
    expect(pop, findsOneWidget);
    final start = tester.widget<ScaleTransition>(pop).scale.value;
    expect(start, lessThan(1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<ScaleTransition>(pop).scale.value, 1);
  });
}
