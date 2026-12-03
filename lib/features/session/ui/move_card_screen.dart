import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/wake_lock.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/animal_view.dart';
import '../../../core/widgets/child_button.dart';
import '../../../core/widgets/countdown_ring.dart';
import '../../../core/widgets/progress_dots.dart';
import '../../../core/widgets/start_button.dart';
import '../../moves/domain/moves.dart';
import '../../progress/domain/progress_doc.dart';
import '../domain/move_timer.dart';
import '../session_controller.dart';

/// Key of the stop alert, for tests.
const stopAlertKey = Key('stop-alert');

class MoveCardScreen extends ConsumerStatefulWidget {
  const MoveCardScreen({super.key});

  @override
  ConsumerState<MoveCardScreen> createState() => _MoveCardScreenState();
}

class _MoveCardScreenState extends ConsumerState<MoveCardScreen> {
  late final SessionController _controller = ref.read(
    sessionControllerProvider.notifier,
  );
  late final WakeLock _wakeLock = ref.read(wakeLockProvider);
  late final AppLifecycleListener _lifecycle;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _wakeLock.enable();
    _lifecycle = AppLifecycleListener(
      onStateChange: (s) {
        if (s == AppLifecycleState.hidden || s == AppLifecycleState.paused) {
          _controller.pause();
        } else if (s == AppLifecycleState.resumed && !_asking) {
          _controller.release();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.cardClosed();
    _wakeLock.disable();
    super.dispose();
  }

  /// Pauses the move and asks whether to stop today's moves.
  Future<void> _askStop() async {
    if (_asking) return;
    _asking = true;
    _controller.pause();
    final stop = await showAdaptiveDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _StopAlert(),
    );
    _asking = false;
    if (stop ?? false) {
      await _controller.stop();
      if (mounted) context.go('/');
    } else {
      _controller.release();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionControllerProvider.select((s) => s?.complete ?? false), (
      _,
      complete,
    ) {
      if (complete) context.go('/done');
    });
    final session = ref.watch(sessionControllerProvider);
    if (session == null) return const Scaffold();
    final t = context.tokens;
    final big = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final width = MediaQuery.sizeOf(context).width;
    final move = moveById(session.moveId);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askStop();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HopSpace.screenMargin,
            ),
            child: Column(
              children: [
                const SizedBox(height: HopSpace.s),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            HopSize.stopButton,
                            HopSize.stopButton,
                          ),
                        ),
                        onPressed: _askStop,
                        child: Text(
                          'Stop',
                          style: context.type.callout.copyWith(
                            color: t.accentText,
                          ),
                        ),
                      ),
                    ),
                    ProgressDots(
                      current: session.index,
                      states: [
                        for (final r in session.results)
                          switch (r) {
                            MoveResult.done => DotState.done,
                            MoveResult.skipped => DotState.skipped,
                            null => DotState.pending,
                          },
                      ],
                    ),
                  ],
                ),
                if (session.soundOff) const _SoundOffBanner(),
                // The prompt always shows in full; the animal shrinks to
                // the room left above it, so nothing is ever clipped.
                Expanded(
                  child: Column(
                    children: [
                      const SizedBox(height: HopSpace.l),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => Center(
                            child: AnimalView(
                              animalId: move.id,
                              size: math.min(
                                width * (big ? 0.30 : 0.58),
                                box.maxHeight,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: HopSpace.l),
                      Text(
                        move.prompt,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 1.1),
                        style: context.type.title,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: HopSpace.l),
                Semantics(
                  label: '${_spokenSeconds(session.remaining)} seconds left',
                  container: true,
                  child: CountdownRing(
                    widthFactor: big ? 0.6 : HopSize.ringWidthFactor,
                    remaining:
                        session.remaining.inMilliseconds /
                        MoveTimer.total.inMilliseconds,
                    full: session.phase == MovePhase.finished,
                    fillColor: session.phase == MovePhase.finished
                        ? t.sun
                        : null,
                    child: _RingCentre(
                      session: session,
                      onStart: _controller.startMove,
                    ),
                  ),
                ),
                const SizedBox(height: HopSpace.l),
                ChildButton(
                  label: 'Skip',
                  secondary: true,
                  onPressed: session.phase == MovePhase.finished
                      ? null
                      : _controller.skip,
                ),
                const SizedBox(height: HopSpace.l),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Seconds left, rounded up to the next 5, so the spoken label changes only
/// every 5 s.
int _spokenSeconds(Duration d) => ((_seconds(d) + 4) ~/ 5) * 5;

int _seconds(Duration d) => (d.inMilliseconds / 1000).ceil();

class _RingCentre extends StatelessWidget {
  const _RingCentre({required this.session, required this.onStart});

  final SessionState session;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final seconds = '${_seconds(session.remaining)}';
    return switch (session.phase) {
      MovePhase.ready => StartButton(onPressed: onStart),
      MovePhase.moving => _digits(context, seconds),
      MovePhase.finished => Padding(
        padding: const EdgeInsets.all(HopSpace.xl),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _Pop(child: Text('Well done', style: context.type.title)),
        ),
      ),
      MovePhase.paused => Padding(
        padding: const EdgeInsets.all(HopSpace.xxl),
        // Only the words shrink; Start keeps its 96 pt.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Paused', style: context.type.headline),
                    Text(seconds, style: context.type.title),
                  ],
                ),
              ),
            ),
            StartButton(onPressed: onStart),
          ],
        ),
      ),
    };
  }

  /// The seconds stay 96 pt even at the largest text size.
  Widget _digits(BuildContext context, String seconds) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
    child: Text(seconds, style: context.type.display),
  );
}

/// Scale pop for the Well done burst. Skipped when animations are off.
class _Pop extends StatefulWidget {
  const _Pop({required this.child});

  final Widget child;

  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: HopMotion.cheerPop,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.6,
    end: 1,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.elasticOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

class _SoundOffBanner extends StatelessWidget {
  const _SoundOffBanner();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.only(top: HopSpace.m),
      padding: const EdgeInsets.all(HopSpace.m),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(HopRadius.control),
        border: Border.all(color: t.accentEdge, width: HopSize.bannerBorder),
      ),
      child: Row(
        children: [
          CustomPaint(
            size: const Size.square(HopSize.stopButton / 2),
            painter: _SpeakerPainter(t.text),
          ),
          const SizedBox(width: HopSpace.m),
          Expanded(
            child: Text(
              'Turn the sound up so you can hear the animals.',
              style: context.type.body,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small speaker with two sound waves.
class _SpeakerPainter extends CustomPainter {
  _SpeakerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w / 12
      ..strokeCap = StrokeCap.round;
    final body = Path()
      ..moveTo(w * 0.05, h * 0.38)
      ..lineTo(w * 0.28, h * 0.38)
      ..lineTo(w * 0.5, h * 0.16)
      ..lineTo(w * 0.5, h * 0.84)
      ..lineTo(w * 0.28, h * 0.62)
      ..lineTo(w * 0.05, h * 0.62)
      ..close();
    canvas
      ..drawPath(body, fill)
      ..drawArc(
        Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: w * 0.22),
        -0.9,
        1.8,
        false,
        line,
      )
      ..drawArc(
        Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: w * 0.4),
        -0.9,
        1.8,
        false,
        line,
      );
  }

  @override
  bool shouldRepaint(_SpeakerPainter old) => old.color != color;
}

class _StopAlert extends StatelessWidget {
  const _StopAlert();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final keep = Text('Keep moving', style: context.type.headline);
    final stop = Text(
      'Stop',
      style: context.type.headline.copyWith(color: t.destructive),
    );
    return AlertDialog.adaptive(
      key: stopAlertKey,
      title: Text("Stop today's moves?", style: context.type.title),
      content: Text('Moves you finished are kept.', style: context.type.body),
      actions: ios
          ? [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => Navigator.of(context).pop(false),
                child: keep,
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.of(context).pop(true),
                child: stop,
              ),
            ]
          : [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: keep,
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: stop,
              ),
            ],
    );
  }
}
