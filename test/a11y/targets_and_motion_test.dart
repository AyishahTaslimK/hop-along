import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/tokens.dart';
import 'package:hop_along/core/widgets/child_button.dart';
import 'package:hop_along/core/widgets/go_button.dart';
import 'package:hop_along/features/parent/ui/parent_gate_sheet.dart';

import '../helpers/pump_app.dart';

/// S-016: sizes of the real controls, and Reduce Motion.
void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  gateTests();
  testWidgets('child controls are at least 72 pt, Grown-ups at least 48', (
    tester,
  ) async {
    await pumpHopApp(tester);
    expect(HopSize.childMinHeight, greaterThanOrEqualTo(72));
    expect(HopSize.grownUpsTarget, greaterThanOrEqualTo(48));
    final go = tester.getSize(find.byType(GoButton));
    expect(go.shortestSide, greaterThanOrEqualTo(72));
    final stickers = tester.getSize(find.byType(ChildButton));
    expect(stickers.height, greaterThanOrEqualTo(72));
    final grown = tester.getSize(
      find
          .ancestor(
            of: find.text('Grown-ups'),
            matching: find.byType(ConstrainedBox),
          )
          .first,
    );
    expect(grown.height, greaterThanOrEqualTo(48));
    expect(grown.width, greaterThanOrEqualTo(48));
  });

  /// The widest sideways move of the sum after a wrong answer.
  Future<double> wrongAnswerTravel(WidgetTester tester) async {
    await pumpHopApp(tester);
    await tester.tap(find.text('Grown-ups'));
    await tester.pumpAndSettle();
    final g = await tester.startGesture(
      tester.getCenter(find.byKey(holdButtonKey)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3100));
    await g.up();
    await tester.pumpAndSettle();
    final sum = find.textContaining('What is');
    final rest = tester.getTopLeft(sum).dx;
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('key-9')));
      await tester.pump();
    }
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(find.text('Not quite. Try this one.'), findsOneWidget);
    var widest = 0.0;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      final d = (tester.getTopLeft(sum).dx - rest).abs();
      if (d > widest) widest = d;
    }
    await tester.pumpAndSettle();
    return widest;
  }

  testWidgets('the gate shakes on a wrong answer (control)', (tester) async {
    expect(await wrongAnswerTravel(tester), greaterThan(0));
  });

  testWidgets('Reduce Motion: a wrong answer in the gate does not shake', (
    tester,
  ) async {
    _reduceMotion(tester);
    expect(await wrongAnswerTravel(tester), 0);
  });

  Future<double> pressedScale(WidgetTester tester) async {
    await pumpHopApp(tester);
    final scale = find.ancestor(
      of: find.text('Stickers'),
      matching: find.byType(AnimatedScale),
    );
    final g = await tester.startGesture(
      tester.getCenter(find.text('Stickers')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final value = tester.widget<AnimatedScale>(scale.first).scale;
    await g.up();
    await tester.pumpAndSettle();
    return value;
  }

  testWidgets('a press scales the button when Reduce Motion is off', (
    tester,
  ) async {
    expect(await pressedScale(tester), HopMotion.pressScale);
  });

  testWidgets('Reduce Motion: a press keeps the button scale at 1.0', (
    tester,
  ) async {
    _reduceMotion(tester);
    expect(await pressedScale(tester), 1.0);
  });
}

void gateTests() {
  testWidgets('Reduce Motion: the gate still needs the full 3 s hold', (
    tester,
  ) async {
    _reduceMotion(tester);
    await pumpHopApp(tester);
    await tester.tap(find.text('Grown-ups'));
    await tester.pumpAndSettle();
    final g = await tester.startGesture(
      tester.getCenter(find.byKey(holdButtonKey)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.textContaining('What is'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1700));
    expect(find.textContaining('What is'), findsOneWidget);
    await g.up();
    await tester.pumpAndSettle();
  });
}
