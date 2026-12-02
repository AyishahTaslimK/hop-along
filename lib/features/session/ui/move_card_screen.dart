import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/wake_lock.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/animal_view.dart';
import '../../../core/widgets/countdown_ring.dart';
import '../../../core/widgets/progress_dots.dart';
import '../../../core/widgets/start_button.dart';
import '../../moves/domain/moves.dart';
import '../../progress/domain/progress_doc.dart';
import '../domain/move_timer.dart';
import 'session_controller.dart';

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

  @override
  void initState() {
    super.initState();
    _wakeLock.enable();
    _lifecycle = AppLifecycleListener(
      onStateChange: (s) {
        if (s == AppLifecycleState.hidden || s == AppLifecycleState.paused) {
          _controller.pause();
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

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    if (session == null) return const Scaffold();
    final t = context.tokens;
    final big = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final width = MediaQuery.sizeOf(context).width;
    final move = moveById(session.moveId);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HopSpace.screenMargin,
          ),
          child: Column(
            children: [
              const SizedBox(height: HopSpace.s),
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
              if (session.soundOff) const _SoundOffBanner(),
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: Column(
                      children: [
                        const SizedBox(height: HopSpace.l),
                        AnimalView(
                          animalId: move.id,
                          size: width * (big ? 0.30 : 0.58),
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
                  fillColor: session.phase == MovePhase.finished ? t.sun : null,
                  child: _RingCentre(
                    session: session,
                    onStart: _controller.startMove,
                  ),
                ),
              ),
              const SizedBox(height: HopSpace.l),
            ],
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
      MovePhase.finished => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('Well done', style: context.type.title),
      ),
      MovePhase.paused => FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Paused', style: context.type.headline),
            Text(seconds, style: context.type.title),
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

class _SoundOffBanner extends StatelessWidget {
  const _SoundOffBanner();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.only(top: HopSpace.m),
      padding: const EdgeInsets.all(HopSpace.m),
      decoration: BoxDecoration(
        color: t.surfaceSunk,
        borderRadius: BorderRadius.circular(HopRadius.control),
      ),
      child: Row(
        children: [
          Icon(Icons.volume_off, color: t.text),
          const SizedBox(width: HopSpace.m),
          Expanded(
            child: Text(
              'Turn the sound up so you can hear the animals.',
              style: context.type.callout,
            ),
          ),
        ],
      ),
    );
  }
}
