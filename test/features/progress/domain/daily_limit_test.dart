import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/progress/domain/daily_limit.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/zoned_clock.dart';

Session _s(String id, String day, {bool finished = true}) => Session(
  id: id,
  localDate: day,
  moves: const [SessionMove('frog', MoveResult.done)],
  finishedAt: finished ? '${day}T09:00:00' : null,
);

ProgressDoc _doc(List<Session> s, {int perDay = 2}) => ProgressDoc(
  settings: Settings(sessionsPerDay: perDay),
  sessions: s,
);

void main() {
  test('rests after two finished sessions today', () {
    const today = '2026-12-02';
    expect(DailyLimit.isResting(_doc([_s('a', today)]), today), isFalse);
    expect(
      DailyLimit.isResting(_doc([_s('a', today), _s('b', today)]), today),
      isTrue,
    );
  });

  test('stopped sessions do not count', () {
    const today = '2026-12-02';
    final doc = _doc([
      _s('a', today),
      _s('b', today, finished: false),
      _s('c', today, finished: false),
    ]);
    expect(DailyLimit.finishedOn(doc, today), 1);
    expect(DailyLimit.isResting(doc, today), isFalse);
  });

  test('sessions of other days do not count', () {
    final doc = _doc([_s('a', '2026-12-01'), _s('b', '2026-12-01')]);
    expect(DailyLimit.isResting(doc, '2026-12-02'), isFalse);
  });

  test('changing the limit updates resting at once', () {
    const today = '2026-12-02';
    final sessions = [_s('a', today), _s('b', today)];
    expect(DailyLimit.isResting(_doc(sessions, perDay: 3), today), isFalse);
    expect(DailyLimit.isResting(_doc(sessions, perDay: 2), today), isTrue);
    expect(DailyLimit.isResting(_doc(sessions, perDay: 1), today), isTrue);
  });

  group('DailyLimit follows localDate() across a modelled DST change', () {
    // What this covers: DailyLimit compares only the local date string, and
    // Clock.localDate() reads the wall-clock fields of now(). The zone is
    // modelled by ZonedEasternClock (a test helper, not production code), so
    // the DST part proves the model and that DailyLimit uses the date it is
    // given. It does not run a real zone change.
    test('Clock.localDate reads wall-clock fields, adds no 24 h', () {
      final late = FakeClock(DateTime(2026, 3, 8, 23, 59));
      expect(late.localDate(), '2026-03-08');
      late.advance(const Duration(minutes: 2));
      expect(late.localDate(), '2026-03-09');
    });

    // America/New_York modelled by ZonedEasternClock (see its doc).
    test('spring forward: a 23-hour day', () {
      // Finished 23:30 EST on Mar 7; the jump is at 02:00, so one real hour
      // later it is 00:30 on Mar 8, a new day.
      final clock = ZonedEasternClock.local(2026, 3, 7, 23, 30);
      final today = clock.localDate();
      expect(today, '2026-03-07');
      final doc = _doc([_s('a', today), _s('b', today)]);
      expect(DailyLimit.isResting(doc, clock.localDate()), isTrue);
      clock.advance(const Duration(hours: 1));
      expect(clock.localDate(), '2026-03-08');
      expect(DailyLimit.isResting(doc, clock.localDate()), isFalse);
      // The 23-hour day of Mar 8 ends 23 real hours after its start.
      final sunday = ZonedEasternClock.local(2026, 3, 8, 0, 30);
      final day = sunday.localDate();
      final done = _doc([_s('a', day), _s('b', day)]);
      sunday.advance(const Duration(hours: 22)); // 23:30 EDT, same day
      expect(sunday.now().hour, 23);
      expect(DailyLimit.isResting(done, sunday.localDate()), isTrue);
      sunday.advance(const Duration(hours: 1));
      expect(DailyLimit.isResting(done, sunday.localDate()), isFalse);
    });

    test('fall back: a 25-hour day', () {
      final clock = ZonedEasternClock.local(2026, 11, 1, 0, 30); // EDT
      final day = clock.localDate();
      expect(day, '2026-11-01');
      final doc = _doc([_s('a', day), _s('b', day)]);
      // 24 real hours later it is 23:30 EST, still Nov 1: still resting.
      clock.advance(const Duration(hours: 24));
      expect(clock.now().hour, 23);
      expect(clock.localDate(), '2026-11-01');
      expect(DailyLimit.isResting(doc, clock.localDate()), isTrue);
      clock.advance(const Duration(hours: 1));
      expect(clock.localDate(), '2026-11-02');
      expect(DailyLimit.isResting(doc, clock.localDate()), isFalse);
    });
  });
}
