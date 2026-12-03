import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../domain/gate_sum.dart';

/// The grown-ups gate: hold for 3 seconds, then answer a sum. Completes
/// with true when the sum was right; false for Close, swipe or back.
Future<bool> showParentGateSheet(BuildContext context) async {
  final solved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(HopRadius.sheet),
      ),
    ),
    builder: (context) => const ParentGateSheet(),
  );
  return solved ?? false;
}

/// The hold button, for tests.
const holdButtonKey = Key('gate-hold');

class ParentGateSheet extends ConsumerStatefulWidget {
  const ParentGateSheet({super.key});

  @override
  ConsumerState<ParentGateSheet> createState() => _ParentGateSheetState();
}

class _ParentGateSheetState extends ConsumerState<ParentGateSheet>
    with TickerProviderStateMixin {
  static const _maxDigits = 2;

  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: HopMotion.gateHold,
    // The 3 s hold is the gate itself, not decoration: Reduce Motion must not
    // shorten it.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_holdStatus);
  late final AnimationController _shaker = AnimationController(
    vsync: this,
    duration: HopMotion.gateShake,
  );

  GateSum? _sum;
  String _entry = '';
  String? _message;
  bool _done = false;

  @override
  void dispose() {
    _hold.dispose();
    _shaker.dispose();
    super.dispose();
  }

  void _holdStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _passHold();
  }

  void _passHold() {
    if (_sum != null) return;
    setState(() {
      _sum = GateSum.next(ref.read(randomProvider));
      _message = null;
    });
  }

  /// The finger that holds. A second finger is ignored.
  int? _pointer;

  void _down(int pointer) {
    if (_sum != null || _pointer != null) return;
    _pointer = pointer;
    setState(() => _message = null);
    _hold.forward(from: 0);
  }

  void _up(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    if (_sum != null || _hold.isCompleted) return;
    _hold.animateBack(0, duration: HopMotion.gateDrain);
    setState(() => _message = 'Keep holding for 3 seconds.');
  }

  void _semanticHold() {
    if (_sum != null || _hold.isAnimating) return;
    setState(() => _message = null);
    _hold.forward(from: 0);
  }

  void _key(String d) {
    if (_entry.length >= _maxDigits) return;
    setState(() => _entry += d);
  }

  void _delete() {
    if (_entry.isEmpty) return;
    setState(() => _entry = _entry.substring(0, _entry.length - 1));
  }

  void _check() {
    final sum = _sum;
    if (_done || sum == null || _entry.isEmpty) return;
    if (int.parse(_entry) == sum.answer) {
      _done = true;
      Navigator.of(context).pop(true);
      return;
    }
    if (!MediaQuery.disableAnimationsOf(context)) _shaker.forward(from: 0);
    setState(() {
      _sum = GateSum.next(ref.read(randomProvider), not: sum);
      _entry = '';
      _message = 'Not quite. Try this one.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'For grown-ups',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HopSpace.screenMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'For grown-ups',
              style: context.type.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HopSpace.xl),
            if (_sum == null) _holdPart(context) else _sumPart(context, _sum!),
            const SizedBox(height: HopSpace.l),
            Semantics(
              button: true,
              label: 'Close',
              excludeSemantics: true,
              onTap: () => Navigator.of(context).pop(false),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(false),
                child: Container(
                  constraints: const BoxConstraints(minHeight: HopSize.rowMin),
                  alignment: Alignment.center,
                  child: Text(
                    'Close',
                    style: context.type.callout.copyWith(color: t.accentText),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _holdBox = Size.square(
    HopSize.holdButton + HopSize.holdRing * 2,
  );

  Widget _holdPart(BuildContext context) {
    final t = context.tokens;
    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Press and hold for 3 seconds',
          excludeSemantics: true,
          // A screen reader keeps no pointer, so it takes the same 3 s hold
          // (UX.md: "the same hold") and cannot release it early.
          onLongPress: _semanticHold,
          child: Listener(
            key: holdButtonKey,
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => _down(e.pointer),
            onPointerMove: (e) {
              if (e.pointer == _pointer &&
                  !(Offset.zero & _holdBox).contains(e.localPosition)) {
                _up(e.pointer);
              }
            },
            onPointerUp: (e) => _up(e.pointer),
            onPointerCancel: (e) => _up(e.pointer),
            child: AnimatedBuilder(
              animation: _hold,
              builder: (context, _) => CustomPaint(
                painter: _HoldRing(
                  progress: _hold.value,
                  fill: t.ringFill,
                  track: t.ringTrack,
                ),
                child: SizedBox.square(
                  dimension: HopSize.holdButton + HopSize.holdRing * 2,
                  child: Center(
                    child: Container(
                      width: HopSize.holdButton,
                      height: HopSize.holdButton,
                      decoration: BoxDecoration(
                        color: t.accent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: t.accentEdge,
                          width: HopSize.lip,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: HopSpace.l),
        // The button already says this to a screen reader.
        ExcludeSemantics(
          child: Text(
            'Press and hold for 3 seconds',
            style: context.type.body,
            textAlign: TextAlign.center,
          ),
        ),
        if (_message != null) ...[
          const SizedBox(height: HopSpace.s),
          Text(
            _message!,
            style: context.type.callout.copyWith(color: t.destructive),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _sumPart(BuildContext context, GateSum sum) {
    final t = context.tokens;
    return Column(
      children: [
        AnimatedBuilder(
          animation: _shaker,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              math.sin(_shaker.value * math.pi * 4) *
                  HopSize.gateShakeTravel *
                  (1 - _shaker.value),
              0,
            ),
            child: child,
          ),
          child: Column(
            children: [
              Text(
                sum.prompt,
                style: context.type.headline,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HopSpace.m),
              Container(
                constraints: const BoxConstraints(
                  minHeight: HopSize.rowMin,
                  minWidth: HopSize.gateKey * 2,
                ),
                padding: const EdgeInsets.symmetric(horizontal: HopSpace.xl),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.surfaceSunk,
                  borderRadius: BorderRadius.circular(HopRadius.control),
                ),
                child: Semantics(
                  label: _entry.isEmpty ? 'Your answer' : 'Your answer $_entry',
                  excludeSemantics: true,
                  child: Text(
                    _entry.isEmpty ? ' ' : _entry,
                    style: context.type.title,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_message != null) ...[
          const SizedBox(height: HopSpace.s),
          Text(
            _message!,
            style: context.type.callout.copyWith(color: t.destructive),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: HopSpace.m),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['del', '0', ''],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: HopSpace.m,
            children: [
              for (final k in row)
                Padding(
                  padding: const EdgeInsets.only(bottom: HopSpace.s),
                  child: k.isEmpty
                      ? const SizedBox.square(dimension: HopSize.gateKey)
                      : _Key(
                          label: k == 'del' ? 'Delete' : k,
                          onTap: k == 'del' ? _delete : () => _key(k),
                        ),
                ),
            ],
          ),
        const SizedBox(height: HopSpace.s),
        Semantics(
          button: true,
          label: 'Check',
          excludeSemantics: true,
          onTap: _check,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _check,
            child: Container(
              height: HopSize.safetyOkHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.accent,
                borderRadius: BorderRadius.circular(HopRadius.full),
                border: Border.all(color: t.accentEdge, width: HopSize.lip),
              ),
              child: Text(
                'Check',
                style: context.type.headline.copyWith(color: t.onAccent),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  _Key({required this.label, required this.onTap})
    : super(key: ValueKey('key-$label'));

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isDelete = label == 'Delete';
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: HopSize.gateKey,
          height: HopSize.gateKey,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.surfaceSunk,
            borderRadius: BorderRadius.circular(HopRadius.control),
          ),
          child: isDelete
              ? Icon(Icons.backspace_outlined, color: t.text)
              : Text(label, style: context.type.title),
        ),
      ),
    );
  }
}

class _HoldRing extends CustomPainter {
  _HoldRing({required this.progress, required this.fill, required this.track});

  final double progress;
  final Color fill;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(HopSize.holdRingStroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = HopSize.holdRingStroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint);
    paint.color = fill;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, paint);
  }

  @override
  bool shouldRepaint(_HoldRing old) =>
      old.progress != progress || old.fill != fill || old.track != track;
}
