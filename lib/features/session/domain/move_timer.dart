enum MovePhase { ready, moving, paused, finished }

/// Pure countdown for one move. Elapsed time is read from the clock values
/// passed in, never from counting ticks, so a late tick cannot stretch a move.
class MoveTimer {
  static const total = Duration(seconds: 20);

  MovePhase phase = MovePhase.ready;
  Duration remaining = total;
  DateTime? _startedAt;
  Duration _remainingAtStart = total;

  /// Ready or paused to moving.
  void start(DateTime now) {
    if (phase != MovePhase.ready && phase != MovePhase.paused) return;
    phase = MovePhase.moving;
    _startedAt = now;
    _remainingAtStart = remaining;
  }

  /// Moving only: recomputes [remaining]; at zero the move is finished.
  void tick(DateTime now) {
    if (phase != MovePhase.moving) return;
    final left = _remainingAtStart - now.difference(_startedAt!);
    if (left <= Duration.zero) {
      remaining = Duration.zero;
      phase = MovePhase.finished;
    } else {
      remaining = left;
    }
  }

  /// Moving to paused with the remaining time frozen. Only [start] resumes.
  void pause(DateTime now) {
    if (phase != MovePhase.moving) return;
    tick(now);
    if (phase == MovePhase.moving) phase = MovePhase.paused;
  }
}
