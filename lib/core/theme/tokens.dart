import 'package:material_ui/material_ui.dart';

/// Space scale (4 pt grid) from DESIGN.md.
abstract final class HopSpace {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double screenMargin = 20;
}

/// Corner radii from DESIGN.md.
abstract final class HopRadius {
  static const double control = 12;
  static const double card = 24;
  static const double sheet = 28;
  static const double full = 999;
}

/// Sizes of child-facing controls from DESIGN.md.
abstract final class HopSize {
  static const double childMinHeight = 72;
  static const double goButton = 168;
  static const double goHalo = 14;
  static const double lip = 3;
  static const double hairline = 1;
  static const double bannerBorder = 2;
  static const double ringStroke = 20;
  static const double ringWidthFactor = 0.72;
  static const double startButton = 96;
  static const double dot = 16;
  static const double dotCurrent = 24;
  static const double holdButton = 88;
  static const double numberKey = 64;
  static const double grownUpsTarget = 48;
  static const double stopButton = 48;
  static const double stickerCellMin = 100;
  static const double safetyOkHeight = 56;
  static const double noteIcon = 36;
  static const double gateKey = 64;
  static const double rowMin = 48;
  static const double holdRing = 10;
  static const double holdRingStroke = 10;
  static const double gateShakeTravel = 12;
}

/// Motion timings from DESIGN.md.
abstract final class HopMotion {
  static const Duration pressDown = Duration(milliseconds: 90);
  static const Duration pressUp = Duration(milliseconds: 250);
  static const double pressScale = 0.94;
  static const Duration cheerPop = Duration(milliseconds: 400);
  static const Duration stickerPop = Duration(milliseconds: 450);
  static const Duration reducedFade = Duration(milliseconds: 200);
  static const Duration animalFrame = Duration(milliseconds: 450);

  /// The sleeping "z" climbs one step per beat, then starts over.
  static const Duration sleepZStep = Duration(milliseconds: 500);
  static const int sleepZSteps = 4;

  /// Climb per step and "z" size, as fractions of the animal disc.
  static const double sleepZRise = 0.06;
  static const double sleepZSize = 0.22;
  static const Duration gateHold = Duration(seconds: 3);
  static const Duration gateDrain = Duration(milliseconds: 250);
  static const Duration gateShake = Duration(milliseconds: 300);
}

/// Colour roles and type ramp from DESIGN.md, light and dark.
@immutable
class HopTokens extends ThemeExtension<HopTokens> {
  const HopTokens({
    required this.background,
    required this.surface,
    required this.surfaceSunk,
    required this.text,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.accentEdge,
    required this.accentText,
    required this.ringFill,
    required this.ringTrack,
    required this.sun,
    required this.success,
    required this.destructive,
    required this.silhouette,
  });

  final Color background;
  final Color surface;
  final Color surfaceSunk;
  final Color text;
  final Color textSecondary;
  final Color accent;
  final Color onAccent;
  final Color accentEdge;
  final Color accentText;
  final Color ringFill;
  final Color ringTrack;
  final Color sun;
  final Color success;
  final Color destructive;
  final Color silhouette;

  static const light = HopTokens(
    background: Color(0xFFFFF8EC),
    surface: Color(0xFFFFFFFF),
    surfaceSunk: Color(0xFFFFEFD6),
    text: Color(0xFF2B1A0E),
    textSecondary: Color(0xFF6B4E37),
    accent: Color(0xFFFF8A1F),
    onAccent: Color(0xFF2B1A0E),
    accentEdge: Color(0xFFB54708),
    accentText: Color(0xFFB54708),
    ringFill: Color(0xFFD9480F),
    ringTrack: Color(0xFFFFE2C2),
    sun: Color(0xFFFFC93C),
    success: Color(0xFF2E7D32),
    destructive: Color(0xFFC62828),
    silhouette: Color(0xFFD6C0A6),
  );

  static const dark = HopTokens(
    background: Color(0xFF1C130C),
    surface: Color(0xFF2A1D13),
    surfaceSunk: Color(0xFF24180F),
    text: Color(0xFFFFF3E6),
    textSecondary: Color(0xFFD9C2AA),
    accent: Color(0xFFFF9A3D),
    onAccent: Color(0xFF1C130C),
    accentEdge: Color(0xFFFFB066),
    accentText: Color(0xFFFFB066),
    ringFill: Color(0xFFFF9A3D),
    ringTrack: Color(0xFF4A3322),
    sun: Color(0xFFFFD25E),
    success: Color(0xFF7BD88F),
    destructive: Color(0xFFFF8A80),
    silhouette: Color(0xFF5E4A38),
  );

  /// Every colour role by name, for the gallery and tests.
  Map<String, Color> get roles => {
    'background': background,
    'surface': surface,
    'surfaceSunk': surfaceSunk,
    'text': text,
    'textSecondary': textSecondary,
    'accent': accent,
    'onAccent': onAccent,
    'accentEdge': accentEdge,
    'accentText': accentText,
    'ringFill': ringFill,
    'ringTrack': ringTrack,
    'sun': sun,
    'success': success,
    'destructive': destructive,
    'silhouette': silhouette,
  };

  @override
  HopTokens copyWith() => this;

  @override
  HopTokens lerp(ThemeExtension<HopTokens>? other, double t) =>
      t < 0.5 || other is! HopTokens ? this : other;
}

/// The type ramp from DESIGN.md. Sizes scale with the OS text size.
class HopTypeRamp {
  const HopTypeRamp(this.color, this.secondary);

  final Color color;
  final Color secondary;

  TextStyle get display => TextStyle(
    fontSize: 96,
    fontWeight: FontWeight.w900,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  TextStyle get largeTitle =>
      TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: color);
  TextStyle get title =>
      TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color);
  TextStyle get headline =>
      TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color);
  TextStyle get body =>
      TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color);
  TextStyle get callout =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color);
  TextStyle get caption =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: secondary);
}
