import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock/ticker.dart';
import '../../core/providers.dart';
import '../../core/storage/doc_store.dart';
import '../moves/domain/moves.dart';
import '../progress/data/progress_repository.dart';
import '../progress/data/progress_providers.dart';
import '../progress/domain/progress_doc.dart';
import 'domain/move_timer.dart';

class SessionState {
  const SessionState({
    required this.sessionId,
    required this.moveIds,
    required this.results,
    this.index = 0,
    this.phase = MovePhase.ready,
    this.remaining = MoveTimer.total,
    this.soundOff = false,
    this.complete = false,
    this.outcome,
  });

  final String sessionId;
  final List<String> moveIds;
  final List<MoveResult?> results;
  final int index;
  final MovePhase phase;
  final Duration remaining;
  final bool soundOff;

  /// True once the last move is over and the session should go to all-done.
  final bool complete;

  /// What the session earned; set together with [complete].
  final FinishOutcome? outcome;

  String get moveId => moveIds[index];

  SessionState copyWith({
    List<MoveResult?>? results,
    int? index,
    MovePhase? phase,
    Duration? remaining,
    bool? soundOff,
    bool? complete,
    FinishOutcome? outcome,
  }) => SessionState(
    sessionId: sessionId,
    moveIds: moveIds,
    results: results ?? this.results,
    index: index ?? this.index,
    phase: phase ?? this.phase,
    remaining: remaining ?? this.remaining,
    soundOff: soundOff ?? this.soundOff,
    complete: complete ?? this.complete,
    outcome: outcome ?? this.outcome,
  );
}

/// Owns the running session: one [MoveTimer], the ticker, speech, music and
/// the cheer. Results are saved before the cheer plays.
class SessionController extends Notifier<SessionState?> {
  static const _tick = Duration(milliseconds: 100);
  static const _cheerPause = Duration(seconds: 2);

  MoveTimer _timer = MoveTimer();
  TickerHandle? _handle;
  Timer? _advanceTimer;

  /// True while an alert or the background holds the "Well done" advance.
  bool _hold = false;

  @override
  SessionState? build() {
    ref.onDispose(_cancelAll);
    return null;
  }

  void _cancelAll() {
    _handle?.cancel();
    _handle = null;
    _advanceTimer?.cancel();
    _advanceTimer = null;
    _hold = false;
  }

  /// Saves a new open session, then shows its first move.
  Future<void> start(List<String> moveIds) async {
    _cancelAll();
    final session = await ref
        .read(progressRepositoryProvider)
        .startSession(moveIds);
    _timer = MoveTimer();
    state = SessionState(
      sessionId: session.id,
      moveIds: moveIds,
      results: List.filled(moveIds.length, null),
    );
    _openCard();
    unawaited(_checkVolume(session.id));
  }

  void _openCard() {
    final s = state!;
    unawaited(ref.read(speechProvider).speak(moveById(s.moveId).prompt));
  }

  Future<void> _checkVolume(String sessionId) async {
    final volume = await ref.read(volumeProbeProvider).volume();
    final s = state;
    if (volume == 0 && s != null && s.sessionId == sessionId && s.index == 0) {
      state = s.copyWith(soundOff: true);
    }
  }

  /// Start: begins the countdown, or resumes the remaining time.
  void startMove() {
    final s = state;
    if (s == null) return;
    if (_timer.phase != MovePhase.ready && _timer.phase != MovePhase.paused) {
      return;
    }
    _timer.start(ref.read(clockProvider).now());
    state = s.copyWith(phase: MovePhase.moving, remaining: _timer.remaining);
    _handle?.cancel();
    _handle = ref.read(tickerProvider).start(_tick, _onTick);
    if (_musicOn) unawaited(ref.read(soundPlayerProvider).playMusic());
  }

  bool get _musicOn =>
      ref.read(progressRepositoryProvider).doc.settings.musicOn;

  void _onTick() {
    final s = state;
    if (s == null) return;
    _timer.tick(ref.read(clockProvider).now());
    if (_timer.phase == MovePhase.finished) {
      unawaited(_finishMove());
    } else {
      state = s.copyWith(remaining: _timer.remaining);
    }
  }

  void _stopClock() {
    _handle?.cancel();
    _handle = null;
    unawaited(ref.read(soundPlayerProvider).stopMusic());
  }

  Future<void> _finishMove() async {
    _stopClock();
    final s = state!;
    final results = [...s.results]..[s.index] = MoveResult.done;
    state = s.copyWith(
      phase: MovePhase.finished,
      remaining: Duration.zero,
      results: results,
    );
    try {
      await ref
          .read(progressRepositoryProvider)
          .recordResult(s.sessionId, s.index, MoveResult.done);
    } on Object catch (e) {
      // The doc stays in memory and the next write saves it again.
      debugPrint('saving result failed: $e');
    }
    if (state?.sessionId != s.sessionId || state?.index != s.index) return;
    unawaited(ref.read(soundPlayerProvider).playCheer());
    if (!_hold) _scheduleAdvance();
  }

  /// App went to the background, or an alert opened: freeze the time.
  void pause() {
    final s = state;
    if (s == null) return;
    if (s.phase == MovePhase.finished) {
      // Hold the advance to the next card until [release].
      _hold = true;
      _advanceTimer?.cancel();
      _advanceTimer = null;
      unawaited(ref.read(speechProvider).stop());
      return;
    }
    if (_timer.phase != MovePhase.moving) return;
    unawaited(ref.read(speechProvider).stop());
    _timer.pause(ref.read(clockProvider).now());
    _stopClock();
    state = s.copyWith(phase: _timer.phase, remaining: _timer.remaining);
    if (_timer.phase == MovePhase.finished) {
      _hold = true;
      unawaited(_finishMove());
    }
  }

  /// The alert closed with Keep moving, or the app came back: let a held
  /// "Well done" go on to the next card.
  void release() {
    if (!_hold) return;
    _hold = false;
    if (state?.phase == MovePhase.finished && _advanceTimer == null) {
      _scheduleAdvance();
    }
  }

  /// At most one pending advance: a second call while one waits does nothing.
  void _scheduleAdvance() {
    if (_advanceTimer != null) return;
    final at = state?.index;
    _advanceTimer = Timer(_cheerPause, () {
      _advanceTimer = null;
      if (state?.index == at) _next();
    });
  }

  void _next() {
    final s = state;
    if (s == null) return;
    _advanceTimer = null;
    if (s.index >= s.moveIds.length - 1) {
      unawaited(_complete(s.sessionId));
      return;
    }
    _timer = MoveTimer();
    state = s.copyWith(
      index: s.index + 1,
      phase: MovePhase.ready,
      remaining: MoveTimer.total,
      soundOff: false,
    );
    _openCard();
  }

  /// Last move over: finish the session (sticker and finishedAt in one save).
  Future<void> _complete(String sessionId) async {
    final repo = ref.read(progressRepositoryProvider);
    FinishOutcome? outcome;
    try {
      outcome = await repo.finishSession(sessionId, ref.read(randomProvider));
    } on StorageException catch (e) {
      // Kept in memory; the next write saves it again.
      debugPrint('saving finish failed: $e');
      outcome = repo.outcomeFor(sessionId);
    }
    final s = state;
    if (s == null || s.sessionId != sessionId || outcome == null) return;
    state = s.copyWith(complete: true, outcome: outcome);
  }

  /// Skip: next card, no cheer, no penalty. Saved as skipped.
  Future<void> skip() async {
    final s = state;
    if (s == null || s.phase == MovePhase.finished) return;
    _cancelAll();
    _timer = MoveTimer();
    unawaited(ref.read(soundPlayerProvider).stopMusic());
    unawaited(ref.read(speechProvider).stop());
    final results = [...s.results]..[s.index] = MoveResult.skipped;
    state = s.copyWith(results: results);
    try {
      await ref
          .read(progressRepositoryProvider)
          .recordResult(s.sessionId, s.index, MoveResult.skipped);
    } on Object catch (e) {
      debugPrint('saving result failed: $e');
    }
    if (state?.sessionId != s.sessionId || state?.index != s.index) return;
    _next();
  }

  /// Stop: leave the session. Finished moves stay saved, the session stays
  /// unfinished, so it gives no sticker and does not count toward the limit.
  Future<void> stop() async {
    _cancelAll();
    unawaited(ref.read(soundPlayerProvider).stopMusic());
    unawaited(ref.read(speechProvider).stop());
    state = null;
  }

  /// The move-card screen closed: stop everything that runs by itself.
  void cardClosed() {
    _cancelAll();
    unawaited(ref.read(soundPlayerProvider).stopMusic());
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState?>(SessionController.new);
