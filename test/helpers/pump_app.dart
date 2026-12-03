import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/app.dart';
import 'package:hop_along/core/providers.dart';
import 'package:hop_along/core/storage/memory_store.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

import 'fakes.dart';

/// Everything a test may want to look at after pumping the app.
class Fakes {
  /// [firstRun] true keeps the doc as given, so the safety note shows.
  /// Otherwise the note counts as already seen (every story but S-008).
  Fakes({ProgressDoc? doc, FakeSoundPlayer? sound, bool firstRun = false})
    : sound = sound ?? FakeSoundPlayer(),
      store = MemoryStore(
        jsonEncode(_seen(doc ?? const ProgressDoc(), firstRun).toJson()),
      );

  static ProgressDoc _seen(ProgressDoc d, bool firstRun) => firstRun
      ? d
      : ProgressDoc(
          settings: d.settings.copyWith(safetyNoteSeen: true),
          sessions: d.sessions,
          stickers: d.stickers,
        );

  final clock = FakeClock(DateTime(2026, 12, 2, 9));
  final ticker = FakeTicker();
  final speech = FakeSpeech();
  final FakeSoundPlayer sound;
  final wakeLock = FakeWakeLock();
  final volume = FakeVolumeProbe();
  final MemoryStore store;
}

/// Provider overrides that swap every real service for a fake.
List<Override> fakeOverrides(Fakes fakes) => [
  clockProvider.overrideWithValue(fakes.clock),
  tickerProvider.overrideWithValue(fakes.ticker),
  randomProvider.overrideWithValue(Random(1)),
  docStoreProvider.overrideWithValue(fakes.store),
  speechProvider.overrideWithValue(fakes.speech),
  soundPlayerProvider.overrideWithValue(fakes.sound),
  wakeLockProvider.overrideWithValue(fakes.wakeLock),
  volumeProbeProvider.overrideWithValue(fakes.volume),
];

/// Pumps the whole app with fakes, a seeded Random(1), a portrait 390x844
/// phone and the router at [path].
Future<Fakes> pumpHopApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  ProgressDoc? doc,
  FakeSoundPlayer? sound,
  String path = '/',
  Brightness brightness = Brightness.light,
  bool firstRun = false,

  /// True: the store cannot be read, so the repository opens read-only.
  bool unreadable = false,
}) async {
  final fakes = Fakes(doc: doc, sound: sound, firstRun: firstRun);
  fakes.store.failReads = unreadable;
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...fakeOverrides(fakes), ...overrides],
      child: HopApp(initialLocation: path),
    ),
  );
  await tester.pumpAndSettle();
  return fakes;
}
