import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/storage/doc_store.dart';
import 'package:hop_along/core/storage/memory_store.dart';
import 'package:hop_along/features/progress/data/progress_repository.dart';

import 'package:hop_along/features/progress/domain/progress_doc.dart';

import '../../../helpers/fakes.dart';

void main() {
  late MemoryStore store;
  late FakeClock clock;
  late ProgressRepository repo;

  setUp(() {
    store = MemoryStore();
    clock = FakeClock(DateTime(2026, 12, 2, 9));
    repo = ProgressRepository(store, clock);
  });

  test('startSession saves an open session for today', () async {
    await repo.load();
    final session = await repo.startSession(['frog', 'owl']);
    expect(session.localDate, '2026-12-02');
    expect(session.finishedAt, isNull);
    final reopened = ProgressRepository(store, clock);
    final doc = await reopened.load();
    expect(doc.sessions, hasLength(1));
    expect(doc.sessions.single.moves.map((m) => m.moveId), ['frog', 'owl']);
    expect(doc.sessions.single.finishedAt, isNull);
  });

  Future<Session> playedSession(List<MoveResult?> results) async {
    final ids = ["frog", "owl", "cat", "bear", "duck"];
    final session = await repo.startSession(ids);
    for (var i = 0; i < results.length; i++) {
      final r = results[i];
      if (r != null) await repo.recordResult(session.id, i, r);
    }
    return session;
  }

  test("finishing twice gives one sticker", () async {
    await repo.load();
    final session = await playedSession([
      MoveResult.done,
      MoveResult.done,
      MoveResult.done,
      MoveResult.skipped,
      MoveResult.skipped,
    ]);
    final before = store.writes;
    final first = await repo.finishSession(session.id, Random(1));
    expect(store.writes, before + 1);
    final second = await repo.finishSession(session.id, Random(2));
    expect(store.writes, before + 1);
    expect(first.sticker, isNotNull);
    expect(second.sticker, first.sticker);
    expect(repo.doc.stickers, hasLength(1));
    expect(repo.doc.stickers.single.earnedLocalDate, "2026-12-02");
    expect(repo.doc.sessions.single.finishedAt, isNotNull);
    final saved = await ProgressRepository(store, clock).load();
    expect(saved.stickers, hasLength(1));
    expect(saved.sessions.single.finishedAt, isNotNull);
  });

  test("too few done finishes the session without a sticker", () async {
    await repo.load();
    final session = await playedSession([
      MoveResult.done,
      MoveResult.done,
      MoveResult.skipped,
      MoveResult.skipped,
      MoveResult.skipped,
    ]);
    final outcome = await repo.finishSession(session.id, Random(1));
    expect(outcome.sticker, isNull);
    expect(outcome.bookWasComplete, isFalse);
    expect(repo.doc.stickers, isEmpty);
    expect(repo.doc.sessions.single.finishedAt, isNotNull);
  });

  test("reload after close keeps stickers", () async {
    await repo.load();
    final session = await playedSession([
      MoveResult.done,
      MoveResult.done,
      MoveResult.done,
      MoveResult.done,
      MoveResult.done,
    ]);
    final outcome = await repo.finishSession(session.id, Random(1));
    final reopened = ProgressRepository(store, clock);
    final doc = await reopened.load();
    expect(doc.stickers.map((s) => s.animalId), [outcome.sticker]);
  });

  test("corrupt file opens as empty and is kept aside", () async {
    store.text = "{this is not json";
    final doc = await repo.load();
    expect(doc.stickers, isEmpty);
    expect(doc.sessions, isEmpty);
    expect(store.corruptText, "{this is not json");
    expect(store.text, isNull);
    await repo.startSession(["frog"]);
    expect(store.text, contains("\"sessions\""));
    expect(store.corruptText, "{this is not json");
  });

  test(
    'R12: finishing a session that has finishedAt adds no second sticker',
    () async {
      await repo.load();
      final session = await playedSession([
        for (var i = 0; i < 5; i++) MoveResult.done,
      ]);
      await repo.finishSession(session.id, Random(1));
      final relaunched = ProgressRepository(store, clock);
      await relaunched.load();
      final again = await relaunched.finishSession(session.id, Random(2));
      expect(again.sticker, isNull);
      expect(
        (await ProgressRepository(store, clock).load()).stickers,
        hasLength(1),
      );
    },
  );

  test('R13: a store that cannot be read or moved aside opens empty', () async {
    for (final bad in [
      _BadStore(readThrows: true),
      _BadStore(text: '{not json', keepThrows: true),
    ]) {
      final doc = await ProgressRepository(bad, clock).load();
      expect(doc.sessions, isEmpty);
      expect(doc.stickers, isEmpty);
    }
  });
}

class _BadStore implements DocStore {
  _BadStore({this.text, this.readThrows = false, this.keepThrows = false});

  final String? text;
  final bool readThrows;
  final bool keepThrows;

  @override
  Future<String?> read() async {
    if (readThrows) throw const FormatException('bad utf8');
    return text;
  }

  @override
  Future<void> write(String text) async {}

  @override
  Future<void> keepCorrupt() async {
    if (keepThrows) throw StorageException('rename failed');
  }
}
