import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/providers.dart';
import 'package:hop_along/core/theme/hop_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// Pumps one widget inside the Hop theme with a [FakeTicker].
Future<FakeTicker> pumpHopWidget(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
}) async {
  final ticker = FakeTicker();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [tickerProvider.overrideWithValue(ticker)],
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: disableAnimations,
        ),
        child: MaterialApp(
          theme: buildHopTheme(brightness),
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );
  return ticker;
}
