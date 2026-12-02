import 'dart:convert';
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

  test('R13: an undecodable store that cannot be moved aside is not '
      'overwritten', () async {
    final bad = _BadStore(text: '{not json', keepThrows: true);
    final repo = ProgressRepository(bad, clock);
    final doc = await repo.load();
    expect(doc.stickers, isEmpty);
    expect(repo.readOnly, isTrue);
    await repo.startSession(['frog']);
    expect(bad.writes, 0);
  });

  test(
    'R18: a decode failure (CorruptDocException) is moved aside as corrupt',
    () async {
      final bad = _BadStore(formatThrows: true);
      final repo = ProgressRepository(bad, clock);
      await repo.load();
      expect(bad.kept, [clock.now().microsecondsSinceEpoch.toString()]);
      expect(repo.readOnly, isFalse);
    },
  );

  r23Tests();
  deleteAllTests();

  test('R18: a read that keeps failing opens read-only, never writes, '
      'never moves the file', () async {
    final bad = _BadStore(readThrows: true);
    final repo = ProgressRepository(bad, clock);
    final doc = await repo.load();
    expect(bad.reads, 3);
    expect(doc.stickers, isEmpty);
    expect(repo.readOnly, isTrue);
    await repo.startSession(['frog']);
    expect(repo.doc.sessions, hasLength(1));
    expect(bad.writes, 0);
    expect(bad.kept, isEmpty);
  });

  test('R4: a failed settings save restores the stored value', () async {
    await repo.load();
    store.failWrites = true;
    await expectLater(
      repo.updateSettings((s) => s.copyWith(sessionsPerDay: 3), strict: true),
      throwsA(isA<StorageException>()),
    );
    expect(repo.doc.settings.sessionsPerDay, 2);
    final seen = <int>[];
    final sub = repo.changes.listen((d) => seen.add(d.settings.sessionsPerDay));
    store.failWrites = false;
    await repo.updateSettings((s) => s.copyWith(sessionsPerDay: 1));
    await sub.cancel();
    expect(repo.doc.settings.sessionsPerDay, 1);
  });

  test('R4: in read-only mode a settings change is not shown', () async {
    final bad = _BadStore(readThrows: true);
    final repo = ProgressRepository(bad, clock);
    await repo.load();
    expect(repo.readOnly, isTrue);
    await repo.updateSettings(
      (s) => s.copyWith(space: Space.small),
      strict: true,
    );
    expect(repo.doc.settings.space, isNot(Space.small));
    expect(bad.writes, 0);
  });
}

class _BadStore implements DocStore {
  _BadStore({
    this.text,
    this.readThrows = false,
    this.formatThrows = false,
    this.keepThrows = false,
  });

  final String? text;
  final bool readThrows;
  final bool formatThrows;
  final bool keepThrows;
  int reads = 0;
  int writes = 0;
  final List<String> kept = [];

  @override
  Future<String?> read() async {
    reads++;
    if (readThrows) throw StorageException('I/O error');
    if (formatThrows) throw CorruptDocException('bad utf8');
    return text;
  }

  @override
  Future<void> write(String text) async {
    writes++;
  }

  @override
  Future<void> keepCorrupt(String tag) async {
    if (keepThrows) throw StorageException('rename failed');
    kept.add(tag);
  }
}

class _FlakyStore extends MemoryStore {
  _FlakyStore(this.failures);
  int failures;

  @override
  Future<String?> read() async {
    if (failures > 0) {
      failures--;
      throw StorageException('busy');
    }
    return super.read();
  }
}

void deleteAllTests() {
  final clock = FakeClock(DateTime(2026, 12, 2, 9));
  const rich = ProgressDoc(
    settings: Settings(
      space: Space.small,
      sessionsPerDay: 3,
      musicOn: false,
      safetyNoteSeen: true,
    ),
    sessions: [
      Session(
        id: 's-1',
        localDate: '2026-12-01',
        moves: [SessionMove('frog', MoveResult.done)],
        finishedAt: '2026-12-01T09:00:00',
      ),
    ],
    stickers: [Sticker('frog', '2026-12-01'), Sticker('owl', '2026-12-01')],
  );

  test('deleteAll removes stickers and sessions and resets the note', () async {
    final store = MemoryStore(jsonEncode(rich.toJson()));
    final repo = ProgressRepository(store, clock);
    await repo.load();
    final seen = <ProgressDoc>[];
    repo.changes.listen(seen.add);
    expect(await repo.deleteAll(), isTrue);
    expect(repo.doc.stickers, isEmpty);
    expect(repo.doc.sessions, isEmpty);
    expect(repo.doc.settings.space, Space.small);
    expect(repo.doc.settings.sessionsPerDay, 3);
    expect(repo.doc.settings.musicOn, isFalse);
    expect(repo.doc.settings.safetyNoteSeen, isFalse);
    // One save, and it is what a relaunch reads.
    expect(store.writes, 1);
    final again = await ProgressRepository(store, clock).load();
    expect(again.stickers, isEmpty);
    expect(again.sessions, isEmpty);
    expect(again.settings.safetyNoteSeen, isFalse);
    expect(again.settings.sessionsPerDay, 3);
    await Future<void>.delayed(Duration.zero);
    expect(seen, hasLength(1));
  });

  test('deleteAll refuses in read-only mode and never writes', () async {
    final store = _FlakyStore(3)..text = jsonEncode(rich.toJson());
    final repo = ProgressRepository(store, clock);
    await repo.load();
    expect(repo.readOnly, isTrue);
    expect(await repo.deleteAll(), isFalse);
    expect(store.writes, 0);
    expect(store.text, jsonEncode(rich.toJson()));
  });

  test('deleteAll with a failing save changes nothing and throws', () async {
    final store = MemoryStore(jsonEncode(rich.toJson()));
    final repo = ProgressRepository(store, clock);
    await repo.load();
    store.failWrites = true;
    await expectLater(repo.deleteAll(), throwsA(isA<StorageException>()));
    expect(repo.doc.stickers, hasLength(2));
    expect(repo.doc.settings.safetyNoteSeen, isTrue);
    expect(store.text, jsonEncode(rich.toJson()));
    // The queue still works afterwards.
    store.failWrites = false;
    expect(await repo.deleteAll(), isTrue);
    expect(repo.doc.stickers, isEmpty);
  });

  test(
    'R2: a failed deleteAll leaves the doc as before for a queued write',
    () async {
      final store = _FirstWriteFails(jsonEncode(rich.toJson()));
      final repo = ProgressRepository(store, clock);
      await repo.load();
      final delete = repo.deleteAll();
      final change = repo.updateSettings((s) => s.copyWith(musicOn: true));
      await expectLater(delete, throwsA(isA<StorageException>()));
      await change;
      expect(repo.doc.stickers, hasLength(2));
      expect(repo.doc.sessions, hasLength(1));
      expect(repo.doc.settings.musicOn, isTrue);
      final saved = await ProgressRepository(store, clock).load();
      expect(saved.stickers, hasLength(2));
      expect(saved.sessions, hasLength(1));
      expect(saved.settings.safetyNoteSeen, isTrue);
    },
  );

  test('R9: the doc is not emptied before the delete save is done', () async {
    final store = MemoryStore(jsonEncode(rich.toJson()));
    final repo = ProgressRepository(store, clock);
    await repo.load();
    final delete = repo.deleteAll();
    expect(repo.doc.stickers, hasLength(2));
    await delete;
    expect(repo.doc.stickers, isEmpty);
  });

  test('deleteAll is not undone by a save queued around it', () async {
    final store = MemoryStore(jsonEncode(rich.toJson()));
    final repo = ProgressRepository(store, clock);
    await repo.load();
    final start = repo.startSession(['frog']);
    final delete = repo.deleteAll();
    await Future.wait([start, delete]);
    final doc = await ProgressRepository(store, clock).load();
    // The old stickers and session never come back.
    expect(doc.stickers, isEmpty);
    expect(doc.sessions.map((s) => s.id), isNot(contains('s-1')));
    expect(doc.settings.safetyNoteSeen, isFalse);
  });
}

void r23Tests() {
  final clock = FakeClock(DateTime(2026, 12, 2, 9));
  test('R23: read-only mode re-reads at startSession and recovers', () async {
    final store = _FlakyStore(3)
      ..text = jsonEncode(
        const ProgressDoc(stickers: [Sticker('frog', '2026-12-01')]).toJson(),
      );
    final repo = ProgressRepository(store, clock);
    await repo.load();
    expect(repo.readOnly, isTrue);
    await repo.startSession(['frog']);
    expect(repo.readOnly, isFalse);
    expect(repo.doc.stickers, hasLength(1));
    expect(repo.doc.sessions, hasLength(1));
    expect(store.writes, 1);
    expect(store.text, contains('frog'));
    expect(
      (await ProgressRepository(store, clock).load()).stickers,
      hasLength(1),
    );
  });

  test('R9: a strict settings save first tries to leave read-only', () async {
    final store = _FlakyStore(3)
      ..text = jsonEncode(
        const ProgressDoc(stickers: [Sticker('frog', '2026-12-01')]).toJson(),
      );
    final repo = ProgressRepository(store, clock);
    await repo.load();
    expect(repo.readOnly, isTrue);
    await repo.updateSettings(
      (s) => s.copyWith(space: Space.small),
      strict: true,
    );
    expect(repo.readOnly, isFalse);
    expect(repo.doc.settings.space, Space.small);
    expect(repo.doc.stickers, hasLength(1));
    expect(store.text, contains('frog'));
  });

  test(
    'R23: still failing at startSession stays read-only, no write',
    () async {
      final store = _FlakyStore(99);
      final repo = ProgressRepository(store, clock);
      await repo.load();
      await repo.startSession(['frog']);
      expect(repo.readOnly, isTrue);
      expect(store.writes, 0);
      expect(repo.doc.sessions, hasLength(1));
    },
  );
}

/// The first write throws, later ones work.
class _FirstWriteFails extends MemoryStore {
  _FirstWriteFails(super.text);
  bool _failed = false;

  @override
  Future<void> write(String value) async {
    if (!_failed) {
      _failed = true;
      throw StorageException('write failed');
    }
    return super.write(value);
  }
}
