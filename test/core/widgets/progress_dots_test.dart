import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/hop_theme.dart';
import 'package:hop_along/core/theme/tokens.dart';
import 'package:hop_along/core/widgets/progress_dots.dart';

import '../../helpers/pump_widget.dart';

void main() {
  testWidgets('R8: done dot is success, current is a 24 pt accent ring', (
    tester,
  ) async {
    await pumpHopWidget(
      tester,
      const ProgressDots(
        current: 1,
        states: [
          DotState.done,
          DotState.pending,
          DotState.pending,
          DotState.pending,
          DotState.pending,
        ],
      ),
    );
    final t = tester.element(find.byType(ProgressDots)).tokens;
    final dots = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .toList();
    expect(dots.first.color, t.success);
    final current = tester.getSize(find.byType(Container).at(1));
    expect(current.width, HopSize.dotCurrent);
    expect(dots[1].color, t.surface);
    expect((dots[1].border! as Border).top.color, t.accentEdge);
    expect((dots[1].border! as Border).top.width, HopSize.lip);
  });
}
