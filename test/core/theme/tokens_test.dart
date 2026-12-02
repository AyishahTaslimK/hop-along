import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Hex values copied from the DESIGN.md colour table.
  const light = {
    'background': 0xFFFFF8EC,
    'surface': 0xFFFFFFFF,
    'surfaceSunk': 0xFFFFEFD6,
    'text': 0xFF2B1A0E,
    'textSecondary': 0xFF6B4E37,
    'accent': 0xFFFF8A1F,
    'onAccent': 0xFF2B1A0E,
    'accentEdge': 0xFFB54708,
    'accentText': 0xFFB54708,
    'ringFill': 0xFFD9480F,
    'ringTrack': 0xFFFFE2C2,
    'sun': 0xFFFFC93C,
    'success': 0xFF2E7D32,
    'destructive': 0xFFC62828,
    'silhouette': 0xFFD6C0A6,
  };
  const dark = {
    'background': 0xFF1C130C,
    'surface': 0xFF2A1D13,
    'surfaceSunk': 0xFF24180F,
    'text': 0xFFFFF3E6,
    'textSecondary': 0xFFD9C2AA,
    'accent': 0xFFFF9A3D,
    'onAccent': 0xFF1C130C,
    'accentEdge': 0xFFFFB066,
    'accentText': 0xFFFFB066,
    'ringFill': 0xFFFF9A3D,
    'ringTrack': 0xFF4A3322,
    'sun': 0xFFFFD25E,
    'success': 0xFF7BD88F,
    'destructive': 0xFFFF8A80,
    'silhouette': 0xFF5E4A38,
  };

  test('light and dark roles match DESIGN.md', () {
    expect(HopTokens.light.roles.length, 15);
    expect(HopTokens.dark.roles.length, 15);
    light.forEach((name, hex) {
      expect(HopTokens.light.roles[name], Color(hex), reason: 'light $name');
    });
    dark.forEach((name, hex) {
      expect(HopTokens.dark.roles[name], Color(hex), reason: 'dark $name');
    });
  });
}
