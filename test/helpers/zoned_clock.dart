import 'package:hop_along/core/clock/clock.dart';

/// A Clock in a real daylight-saving zone (US Eastern: EST = UTC-5, EDT =
/// UTC-4; DST starts the second Sunday of March at 02:00 local and ends the
/// first Sunday of November at 02:00 local, 2026 rules).
///
/// Dart cannot switch the process time zone inside a test, so the zone is
/// modelled here: the clock holds a real UTC instant ([instant]) and [now]
/// returns the wall-clock reading for it, the same shape `DateTime.now()`
/// gives on a phone in that zone. Moving [instant] by real hours across the
/// change gives 23-hour and 25-hour days, which a fixed offset cannot.
class ZonedEasternClock extends Clock {
  ZonedEasternClock(this.instant);

  /// A wall-clock reading in the zone, as a UTC instant. Only valid outside
  /// the repeated hour.
  factory ZonedEasternClock.local(
    int y,
    int m,
    int d, [
    int h = 0,
    int mi = 0,
  ]) {
    final guess = DateTime.utc(y, m, d, h, mi);
    // Try EDT first (UTC-4), then EST (UTC-5); keep the one that round-trips.
    for (final offset in [4, 5]) {
      final c = ZonedEasternClock(guess.add(Duration(hours: offset)));
      final n = c.now();
      if (n.year == y && n.month == m && n.day == d && n.hour == h) return c;
    }
    throw ArgumentError('no such local time');
  }

  DateTime instant;

  static const _springUtcHour = 7; // 02:00 EST
  static const _fallUtcHour = 6; // 02:00 EDT

  static DateTime _nthSunday(int year, int month, int n) {
    var d = DateTime.utc(year, month, 1);
    while (d.weekday != DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d.add(Duration(days: 7 * (n - 1)));
  }

  bool _isDst(DateTime utc) {
    final start = _nthSunday(
      utc.year,
      3,
      2,
    ).add(const Duration(hours: _springUtcHour));
    final end = _nthSunday(
      utc.year,
      11,
      1,
    ).add(const Duration(hours: _fallUtcHour));
    return !utc.isBefore(start) && utc.isBefore(end);
  }

  @override
  DateTime now() {
    final shifted = instant.add(Duration(hours: _isDst(instant) ? -4 : -5));
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
    );
  }

  void advance(Duration d) => instant = instant.add(d);
}
