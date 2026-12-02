import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/hop_theme.dart';
import 'package:hop_along/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart' show Icons, Scaffold;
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

  testWidgets(
    'R9: sound banner is a surface card with a 2 pt accentEdge border',
    (tester) async {
      final fakes = await pumpHopApp(tester);
      fakes.volume.level = 0;
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      const text = 'Turn the sound up so you can hear the animals.';
      final t = tester.element(find.text(text)).tokens;
      final box = tester.widget<Container>(
        find
            .ancestor(of: find.text(text), matching: find.byType(Container))
            .first,
      );
      final deco = box.decoration! as BoxDecoration;
      expect(deco.color, t.surface);
      expect(deco.borderRadius, BorderRadius.circular(HopRadius.control));
      final border = deco.border! as Border;
      expect(border.top.color, t.accentEdge);
      expect(border.top.width, 2);
      expect(tester.widget<Text>(find.text(text)).style!.fontSize, 18);
      expect(find.byIcon(Icons.volume_off), findsNothing);
    },
  );

  testWidgets('R10: the stop alert adapts to the platform', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Scaffold), matching: find.text('Stop')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'CupertinoPopupSurface',
      ),
      findsOneWidget,
    );
    expect(find.text('Keep moving'), findsOneWidget);
  });
}
