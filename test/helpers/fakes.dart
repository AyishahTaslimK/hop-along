import 'package:hop_along/core/clock/clock.dart';
import 'package:hop_along/core/clock/ticker.dart';
import 'package:hop_along/core/platform/sound_player.dart';
import 'package:hop_along/core/platform/speech.dart';
import 'package:hop_along/core/platform/volume_probe.dart';
import 'package:hop_along/core/platform/wake_lock.dart';

class FakeClock extends Clock {
  FakeClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration d) => current = current.add(d);
}

class FakeTicker extends Ticker {
  final List<void Function()> _listeners = [];
  Duration? every;

  int get active => _listeners.length;

  @override
  TickerHandle start(Duration every, void Function() onTick) {
    this.every = every;
    _listeners.add(onTick);
    return _FakeHandle(() => _listeners.remove(onTick));
  }

  void fire() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }
}

class _FakeHandle implements TickerHandle {
  _FakeHandle(this._cancel);
  final void Function() _cancel;

  @override
  void cancel() => _cancel();
}

class FakeSpeech implements Speech {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

class FakeSoundPlayer implements SoundPlayer {
  final List<String> played = [];
  bool musicOn = false;

  @override
  Future<void> playMusic() async {
    musicOn = true;
    played.add('music');
  }

  @override
  Future<void> stopMusic() async => musicOn = false;

  @override
  Future<void> playCheer() async => played.add('cheer');
}

class FakeWakeLock implements WakeLock {
  bool enabled = false;

  @override
  Future<void> enable() async => enabled = true;

  @override
  Future<void> disable() async => enabled = false;
}

class FakeVolumeProbe implements VolumeProbe {
  double? level = 0.5;

  @override
  Future<double?> volume() async => level;
}
