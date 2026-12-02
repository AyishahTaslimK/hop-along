import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'clock/clock.dart';
import 'clock/ticker.dart';
import 'platform/sound_player.dart';
import 'platform/speech.dart';
import 'platform/volume_probe.dart';
import 'platform/wake_lock.dart';
import 'storage/doc_store.dart';

/// Real implementations are wired in main.dart; tests override all of these.
final clockProvider = Provider<Clock>((ref) => const SystemClock());
final tickerProvider = Provider<Ticker>((ref) => const PeriodicTicker());
final randomProvider = Provider<Random>((ref) => Random());
final docStoreProvider = Provider<DocStore>(
  (ref) => throw UnimplementedError('docStoreProvider must be overridden'),
);
final speechProvider = Provider<Speech>((ref) => FlutterTtsSpeech());
final soundPlayerProvider = Provider<SoundPlayer>((ref) => AudioSoundPlayer());
final wakeLockProvider = Provider<WakeLock>((ref) => WakelockPlusLock());
final volumeProbeProvider = Provider<VolumeProbe>((ref) => SystemVolumeProbe());
