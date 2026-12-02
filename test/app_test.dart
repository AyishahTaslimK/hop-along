import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/tokens.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('home placeholder uses theme background in light and dark', (
    tester,
  ) async {
    await pumpHopApp(tester);
    expect(find.text('Hop Along'), findsOneWidget);
    var ctx = tester.element(find.text('Hop Along'));
    expect(Theme.of(ctx).scaffoldBackgroundColor, const Color(0xFFFFF8EC));
    expect(Theme.of(ctx).extension<HopTokens>()!.text, const Color(0xFF2B1A0E));

    await pumpHopApp(tester, brightness: Brightness.dark);
    ctx = tester.element(find.text('Hop Along'));
    expect(Theme.of(ctx).scaffoldBackgroundColor, const Color(0xFF1C130C));
    expect(Theme.of(ctx).extension<HopTokens>()!.text, const Color(0xFFFFF3E6));
  });
}
