import 'package:date_logic/date_logic.dart';

/// The only place in the app that reads the time.
abstract class Clock {
  const Clock();

  DateTime now();

  /// Local calendar day as `yyyy-MM-dd`.
  String localDate() => toIsoDate(now());
}

class SystemClock extends Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
