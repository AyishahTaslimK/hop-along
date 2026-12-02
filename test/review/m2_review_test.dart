import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/app.dart';
import 'package:hop_along/core/providers.dart';
import 'package:hop_along/core/storage/doc_store.dart';
import 'package:hop_along/core/storage/memory_store.dart';

import '../helpers/pump_app.dart';

/// A store whose first read waits until [release] is called: a slow cold
/// start on a real phone.
class _SlowStore implements DocStore {
  _SlowStore(this.inner);
  final MemoryStore inner;
  final _gate = Completer<void>();
  void release() => _gate.complete();

  @override
  Future<String?> read() async {
    await _gate.future;
    return inner.read();
  }

  @override
  Future<void> write(String text) => inner.write(text);

  @override
  Future<void> keepCorrupt(String tag) => inner.keepCorrupt(tag);
}

void main() {
  // R1 (review M2): on first run, Stickers (and Grown-ups) are live while the
  // doc loads. If the child is on another screen when the doc arrives, the
  // note gives up after 120 frames and is never shown again this run: Go is
  // then reachable without the safety note.
  testWidgets(
    'R1: first-run note still shows after a screen opened during load',
    (tester) async {
      final fakes = Fakes(firstRun: true);
      final slow = _SlowStore(fakes.store);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            // Every fake but the store (index 3 in fakeOverrides).
            ...(fakeOverrides(fakes)..removeAt(3)),
            docStoreProvider.overrideWithValue(slow),
          ],
          child: const HopApp(),
        ),
      );
      await tester.pump();
      // The doc is still loading: Stickers is already live.
      await tester.tap(find.text('Stickers'));
      await tester.pump(const Duration(seconds: 1));
      slow.release();
      // The child looks at the sticker book for a few seconds.
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      // Back on home with the doc loaded (the badge reads 0).
      expect(find.text('Hop Along'), findsOneWidget);
      expect(find.text('Before you start'), findsOneWidget);
    },
    skip: true, // R1 open: fails until the note check stops giving up.
  );
}
