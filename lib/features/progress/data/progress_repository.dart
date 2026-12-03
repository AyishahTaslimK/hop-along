import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/clock/clock.dart';
import '../../../core/storage/doc_store.dart';
import '../../moves/domain/moves.dart';
import '../domain/progress_doc.dart';
import '../domain/sticker_rule.dart';

/// What a finished session earned.
class FinishOutcome {
  const FinishOutcome({
    required this.sticker,
    required this.doneCount,
    required this.bookWasComplete,
    required this.bookNowComplete,
    required this.animalIds,
  });

  /// Animal id of the new sticker, or null.
  final String? sticker;
  final int doneCount;

  /// All 30 animals were owned before this session.
  final bool bookWasComplete;

  /// This session's sticker was number 30.
  final bool bookNowComplete;

  /// The session's five animals, for the too-few screen.
  final List<String> animalIds;
}

/// Loads and saves the [ProgressDoc]. Every change updates the in-memory
/// doc first, then saves through one writer queue. A failed save throws
/// [StorageException] but the in-memory doc is kept; the next write saves
/// everything again.
class ProgressRepository {
  ProgressRepository(this._store, this._clock);

  final DocStore _store;
  final Clock _clock;
  final _changes = StreamController<ProgressDoc>.broadcast();
  ProgressDoc _doc = const ProgressDoc();
  bool _loaded = false;
  bool _readOnly = false;
  static const _readAttempts = 3;
  Future<void> _queue = Future.value();
  final Map<String, FinishOutcome> _outcomes = {};

  ProgressDoc get doc => _doc;
  Stream<ProgressDoc> get changes => _changes.stream;

  Future<ProgressDoc> load() async {
    if (_loaded) return _doc;
    _doc = await _readDoc();
    _loaded = true;
    return _doc;
  }

  /// True when the file could not be read or moved aside. The doc is then
  /// empty and held in memory only: nothing is written, so the file on disk
  /// is never overwritten.
  bool get readOnly => _readOnly;

  Future<ProgressDoc> _readDoc() async {
    String? text;
    for (var attempt = 0; attempt < _readAttempts; attempt++) {
      try {
        text = await _store.read();
        break;
      } on StorageException catch (e) {
        // A read error (I/O, busy) says nothing about the file: retry.
        debugPrint('reading the progress file failed: $e');
        if (attempt == _readAttempts - 1) {
          _readOnly = true;
          return const ProgressDoc();
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
      } on CorruptDocException {
        // Bytes that are not valid text: a decode error.
        return _moveAside();
      }
    }
    if (text == null) return const ProgressDoc();
    try {
      return ProgressDoc.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } on Object {
      return _moveAside();
    }
  }

  /// Keeps an undecodable file under a unique name and opens an empty book.
  /// If it cannot be moved, open read-only rather than overwrite it.
  Future<ProgressDoc> _moveAside() async {
    try {
      await _store.keepCorrupt('${_clock.now().microsecondsSinceEpoch}');
    } on Object catch (e) {
      debugPrint('keeping the corrupt file failed: $e');
      _readOnly = true;
    }
    return const ProgressDoc();
  }

  Future<void> _apply(ProgressDoc next) {
    _doc = next;
    _changes.add(next);
    if (_readOnly) return Future.value();
    final text = jsonEncode(next.toJson());
    final write = _queue.then((_) => _store.write(text));
    _queue = write.catchError((Object _) {});
    return write;
  }

  /// In read-only mode, tries the file once more. If it now reads and
  /// decodes, adopts it (never writing the empty in-memory doc over it).
  Future<void> _tryLeaveReadOnly() async {
    if (!_readOnly) return;
    try {
      final text = await _store.read();
      _doc = text == null
          ? const ProgressDoc()
          : ProgressDoc.fromJson(jsonDecode(text) as Map<String, dynamic>);
      _readOnly = false;
    } on Object catch (e) {
      debugPrint('re-reading the progress file failed: $e');
    }
  }

  /// Changes the settings and saves at once. With [strict] (Grown-ups
  /// controls), a change that cannot be saved is not kept: in read-only mode
  /// nothing changes, and after a failed save the stored value comes back.
  /// Returns false when refused (strict and read-only), true otherwise.
  /// Without it (the first-run note flag) the change stays in memory, so the
  /// app never gets stuck behind a note that cannot be saved.
  Future<bool> updateSettings(
    Settings Function(Settings) change, {
    bool strict = false,
  }) {
    return _afterDelete(() async {
      if (strict) await _tryLeaveReadOnly();
      final before = _doc.settings;
      if (strict && _readOnly) {
        debugPrint('settings change refused: the progress file is read-only');
        return false;
      }
      final next = ProgressDoc(
        settings: change(before),
        sessions: _doc.sessions,
        stickers: _doc.stickers,
      );
      try {
        await _apply(next);
        return true;
      } on Object {
        if (strict && identical(_doc, next)) {
          _doc = ProgressDoc(
            settings: before,
            sessions: next.sessions,
            stickers: next.stickers,
          );
          _changes.add(_doc);
        }
        rethrow;
      }
    });
  }

  /// Set while a delete all progress is saving. Every other change waits for
  /// it, so it builds on the doc as it is after the delete (emptied if the
  /// save worked, untouched if it failed). Never completes with an error.
  Future<void>? _deleting;

  Future<T> _afterDelete<T>(Future<T> Function() change) {
    final pending = _deleting;
    if (pending == null) return change();
    return pending.then((_) => _afterDelete(change));
  }

  /// Delete all progress: no sessions, no stickers, settings kept except
  /// `safetyNoteSeen` (false, so the note shows again). ONE save through the
  /// writer queue; a failed save leaves the doc untouched and throws
  /// [StorageException]. Refuses (false, nothing written) in read-only mode, where the file on disk is not ours to
  /// replace.
  Future<bool> deleteAll() => _afterDelete(_deleteAll);

  Future<bool> _deleteAll() async {
    if (_readOnly) return false;
    final next = ProgressDoc(
      settings: _doc.settings.copyWith(safetyNoteSeen: false),
    );
    final text = jsonEncode(next.toJson());
    final done = Completer<void>();
    _deleting = done.future;
    final write = _queue.then((_) => _store.write(text));
    _queue = write.catchError((Object _) {});
    try {
      await write;
      _doc = next;
      _outcomes.clear();
      _changes.add(next);
      return true;
    } finally {
      _deleting = null;
      done.complete();
    }
  }

  /// Saves a new open session for today before the move card shows. If the
  /// save fails the session is kept in memory and returned anyway.
  Future<Session> startSession(List<String> moveIds) async {
    await _tryLeaveReadOnly();
    // After the await: a delete that began meanwhile must finish first.
    return _afterDelete(() => _startSession(moveIds));
  }

  Future<Session> _startSession(List<String> moveIds) async {
    final session = Session(
      id: 's-${_clock.now().microsecondsSinceEpoch}',
      localDate: _clock.localDate(),
      moves: [for (final id in moveIds) SessionMove(id)],
    );
    try {
      await _apply(
        ProgressDoc(
          settings: _doc.settings,
          sessions: [..._doc.sessions, session],
          stickers: _doc.stickers,
        ),
      );
    } on StorageException catch (e) {
      // The session stays in memory and the next write saves it, as for
      // results; the child still gets to move.
      debugPrint('saving the new session failed: $e');
    }
    return session;
  }

  /// Saves one move result. Saved before the cheer plays.
  Future<void> recordResult(String sessionId, int index, MoveResult result) {
    return _afterDelete(() => _recordResult(sessionId, index, result));
  }

  Future<void> _recordResult(String sessionId, int index, MoveResult result) {
    return _apply(
      _withSession(sessionId, (s) {
        final moves = [...s.moves];
        moves[index] = SessionMove(moves[index].moveId, result);
        return Session(
          id: s.id,
          localDate: s.localDate,
          moves: moves,
          finishedAt: s.finishedAt,
        );
      }),
    );
  }

  /// The outcome of a session that was finished, even if its save failed.
  FinishOutcome? outcomeFor(String sessionId) => _outcomes[sessionId];

  /// Ends a session: finishedAt and the sticker (if any) go in ONE save.
  /// Calling it again for the same session changes nothing.
  Future<FinishOutcome> finishSession(String sessionId, Random random) =>
      _afterDelete(() => _finishSession(sessionId, random));

  Future<FinishOutcome> _finishSession(String sessionId, Random random) async {
    final known = _outcomes[sessionId];
    if (known != null) return known;
    final session = _doc.sessions.firstWhere((s) => s.id == sessionId);
    final owned = {for (final s in _doc.stickers) s.animalId};
    final done = [
      for (final m in session.moves)
        if (m.result == MoveResult.done) m.moveId,
    ];
    if (session.finishedAt != null) {
      // Already finished (before a relaunch): never add a second sticker.
      return FinishOutcome(
        sticker: null,
        doneCount: done.length,
        bookWasComplete: owned.length >= kMoves.length,
        bookNowComplete: false,
        animalIds: [for (final m in session.moves) m.moveId],
      );
    }
    final sticker = StickerRule.pick(done, owned, random);
    final outcome = FinishOutcome(
      sticker: sticker,
      doneCount: done.length,
      bookWasComplete: owned.length >= kMoves.length,
      bookNowComplete: sticker != null && owned.length + 1 >= kMoves.length,
      animalIds: [for (final m in session.moves) m.moveId],
    );
    _outcomes[sessionId] = outcome;
    final finished = _withSession(
      sessionId,
      (s) => Session(
        id: s.id,
        localDate: s.localDate,
        moves: s.moves,
        finishedAt: _clock.now().toIso8601String(),
      ),
    );
    await _apply(
      ProgressDoc(
        settings: finished.settings,
        sessions: finished.sessions,
        stickers: [
          ...finished.stickers,
          if (sticker != null) Sticker(sticker, _clock.localDate()),
        ],
      ),
    );
    return outcome;
  }

  ProgressDoc _withSession(String id, Session Function(Session) change) =>
      ProgressDoc(
        settings: _doc.settings,
        sessions: [for (final s in _doc.sessions) s.id == id ? change(s) : s],
        stickers: _doc.stickers,
      );
}
