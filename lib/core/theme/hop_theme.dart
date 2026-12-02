import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

extension HopContext on BuildContext {
  HopTokens get tokens => Theme.of(this).extension<HopTokens>()!;
  HopTypeRamp get type => HopTypeRamp(tokens.text, tokens.textSecondary);
}

ThemeData buildHopTheme(Brightness brightness) {
  final t = brightness == Brightness.dark ? HopTokens.dark : HopTokens.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: t.accent,
        brightness: brightness,
      ).copyWith(
        surface: t.surface,
        onSurface: t.text,
        primary: t.accent,
        onPrimary: t.onAccent,
        error: t.destructive,
      );
  final ramp = HopTypeRamp(t.text, t.textSecondary);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    canvasColor: t.background,
    textTheme: TextTheme(
      displayLarge: ramp.display,
      headlineLarge: ramp.largeTitle,
      headlineMedium: ramp.title,
      titleLarge: ramp.headline,
      bodyLarge: ramp.body,
      bodyMedium: ramp.callout,
      bodySmall: ramp.caption,
    ),
    extensions: [t],
  );
}
