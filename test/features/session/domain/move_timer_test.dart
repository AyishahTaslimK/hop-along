import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/session/domain/move_timer.dart';

void main() {
  final t0 = DateTime(2026, 12, 2, 9);

  test('runs 20 s from Start then finishes', () {
    final timer = MoveTimer()..start(t0);
    expect(timer.phase, MovePhase.moving);
    timer.tick(t0.add(const Duration(seconds: 19, milliseconds: 900)));
    expect(timer.phase, MovePhase.moving);
    expect(timer.remaining, const Duration(milliseconds: 100));
    timer.tick(t0.add(const Duration(seconds: 20)));
    expect(timer.phase, MovePhase.finished);
    expect(timer.remaining, Duration.zero);
  });

  test('pauses when backgrounded and does not finish by itself', () {
    final timer = MoveTimer()..start(t0);
    timer.pause(t0.add(const Duration(seconds: 5)));
    expect(timer.phase, MovePhase.paused);
    expect(timer.remaining, const Duration(seconds: 15));
    timer.tick(t0.add(const Duration(minutes: 5)));
    expect(timer.phase, MovePhase.paused);
    expect(timer.remaining, const Duration(seconds: 15));
  });

  test('Start resumes the remaining time', () {
    final timer = MoveTimer()..start(t0);
    timer.pause(t0.add(const Duration(seconds: 5)));
    final later = t0.add(const Duration(minutes: 1));
    timer.start(later);
    expect(timer.phase, MovePhase.moving);
    timer.tick(later.add(const Duration(seconds: 14)));
    expect(timer.phase, MovePhase.moving);
    timer.tick(later.add(const Duration(seconds: 15)));
    expect(timer.phase, MovePhase.finished);
  });

  test('a 3 s gap between ticks still ends at 20 s', () {
    final timer = MoveTimer()..start(t0);
    timer.tick(t0.add(const Duration(seconds: 17)));
    expect(timer.phase, MovePhase.moving);
    timer.tick(t0.add(const Duration(seconds: 20)));
    expect(timer.phase, MovePhase.finished);
    expect(timer.remaining, Duration.zero);
  });
}
