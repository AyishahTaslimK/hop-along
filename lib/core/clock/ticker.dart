import 'dart:async';

/// Calls [onTick] on a fixed beat until the returned handle is cancelled.
abstract class Ticker {
  const Ticker();

  TickerHandle start(Duration every, void Function() onTick);
}

abstract class TickerHandle {
  void cancel();
}

class PeriodicTicker extends Ticker {
  const PeriodicTicker();

  @override
  TickerHandle start(Duration every, void Function() onTick) =>
      _TimerHandle(Timer.periodic(every, (_) => onTick()));
}

class _TimerHandle implements TickerHandle {
  _TimerHandle(this._timer);
  final Timer _timer;

  @override
  void cancel() => _timer.cancel();
}
