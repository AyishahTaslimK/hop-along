import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/widgets/child_button.dart';
import 'package:hop_along/core/widgets/go_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_widget.dart';

void main() {
  testWidgets('child buttons are 72 pt or taller with labels', (tester) async {
    var taps = 0;
    await pumpHopWidget(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChildButton(label: 'Start', onPressed: () => taps++),
          ChildButton(label: 'Skip', secondary: true, onPressed: () => taps++),
          GoButton(onPressed: () => taps++),
        ],
      ),
    );
    for (final label in ['Start', 'Skip']) {
      final size = tester.getSize(find.bySemanticsLabel(label));
      expect(size.height, greaterThanOrEqualTo(72), reason: label);
    }
    final go = tester.getSize(find.bySemanticsLabel('Go'));
    expect(go.height, greaterThanOrEqualTo(72));
    await tester.tap(find.bySemanticsLabel('Start'));
    await tester.tap(find.bySemanticsLabel('Go'));
    expect(taps, 2);
  });
}
