import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/hop_theme.dart';

/// A disc of sun with rays around it, drawn behind a sticker.
class SunRays extends StatelessWidget {
  const SunRays({super.key, required this.size, this.child});

  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RaysPainter(ray: t.sun, disc: t.ringTrack),
        child: Center(child: child),
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  _RaysPainter({required this.ray, required this.disc});

  static const _rays = 16;

  final Color ray;
  final Color disc;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final paint = Paint()
      ..color = ray
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _rays; i++) {
      final a = math.pi * 2 * i / _rays;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * (r * 0.84), c + dir * (r * 0.98), paint);
    }
    canvas.drawCircle(c, r * 0.78, Paint()..color = disc);
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.ray != ray || old.disc != disc;
}
