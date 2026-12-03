import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/tokens.dart';
import 'package:hop_along/core/widgets/countdown_ring.dart';
import 'package:material_ui/material_ui.dart' show Size, Text;

import '../../../helpers/pump_app.dart';

/// The move prompt must never be cut off: on a real phone the tails of
/// "y" and "p" in "butterfly" and "puppy" were clipped because the prompt
/// sat at the bottom edge of a scroll area that was too short.
void main() {
  const sizes = [Size(393, 780), Size(390, 844), Size(360, 640)];
  const scales = [1.0, 1.1, 1.3];

  for (final size in sizes) {
    for (final scale in scales) {
      testWidgets(
        'every prompt is fully visible at ${size.width}x${size.height}, '
        'text x$scale',
        (tester) async {
          await pumpHopApp(tester);
          tester.view.physicalSize = size;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.tap(find.text('Go'));
          await tester.pumpAndSettle();

          for (var card = 0; card < 5; card++) {
            final prompt = find.byWidgetPredicate(
              (w) => w is Text && w.maxLines == 3,
            );
            expect(prompt, findsOneWidget);
            final text = tester.getRect(prompt);
            final ringTop = tester.getRect(find.byType(CountdownRing)).top;
            expect(text.top, greaterThanOrEqualTo(0));
            expect(
              text.bottom,
              lessThanOrEqualTo(ringTop - HopSpace.l + 0.5),
              reason: 'prompt on card ${card + 1} runs into the ring area',
            );
            if (card < 4) {
              await tester.tap(find.text('Skip'));
              await tester.pumpAndSettle();
            }
          }
        },
      );
    }
  }
}
