import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/hop_theme.dart';
import '../theme/tokens.dart';

/// Ring that empties as [remaining] (1.0 full to 0.0 empty) falls. The
/// [child] sits in the centre (Start button or the seconds).
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.remaining,
    this.child,
    this.widthFactor = HopSize.ringWidthFactor,
    this.fillColor,
    this.full = false,
  });

  final double remaining;
  final Widget? child;
  final double widthFactor;
  final Color? fillColor;

  /// Draws the whole ring in the fill colour (a finished move).
  final bool full;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final side = MediaQuery.sizeOf(context).width * widthFactor;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _RingPainter(
          remaining: full ? 1.0 : remaining.clamp(0.0, 1.0),
          fill: fillColor ?? t.ringFill,
          track: t.ringTrack,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.remaining,
    required this.fill,
    required this.track,
  });

  final double remaining;
  final Color fill;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height,
    ).deflate(HopSize.ringStroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = HopSize.ringStroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (remaining > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * remaining,
        false,
        paint..color = fill,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.remaining != remaining || old.fill != fill || old.track != track;
}
