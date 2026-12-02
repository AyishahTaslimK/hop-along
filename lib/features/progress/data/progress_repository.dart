import 'dart:async';
import 'dart:convert';

import '../../../core/clock/clock.dart';
import '../../../core/storage/doc_store.dart';
import '../domain/progress_doc.dart';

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
  Future<void> _queue = Future.value();

  ProgressDoc get doc => _doc;
  Stream<ProgressDoc> get changes => _changes.stream;

  Future<ProgressDoc> load() async {
    if (_loaded) return _doc;
    _doc = await _readDoc();
    _loaded = true;
    return _doc;
  }

  Future<ProgressDoc> _readDoc() async {
    final text = await _store.read();
    if (text == null) return const ProgressDoc();
    try {
      return ProgressDoc.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } on Object {
      return const ProgressDoc();
    }
  }

  Future<void> _apply(ProgressDoc next) {
    _doc = next;
    _changes.add(next);
    final text = jsonEncode(next.toJson());
    final write = _queue.then((_) => _store.write(text));
    _queue = write.catchError((Object _) {});
    return write;
  }

  /// Saves a new open session for today before the move card shows.
  Future<Session> startSession(List<String> moveIds) async {
    final session = Session(
      id: 's-${_clock.now().microsecondsSinceEpoch}',
      localDate: _clock.localDate(),
      moves: [for (final id in moveIds) SessionMove(id)],
    );
    await _apply(
      ProgressDoc(
        settings: _doc.settings,
        sessions: [..._doc.sessions, session],
        stickers: _doc.stickers,
      ),
    );
    return session;
  }

  /// Saves one move result. Saved before the cheer plays.
  Future<void> recordResult(String sessionId, int index, MoveResult result) {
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

  ProgressDoc _withSession(String id, Session Function(Session) change) =>
      ProgressDoc(
        settings: _doc.settings,
        sessions: [for (final s in _doc.sessions) s.id == id ? change(s) : s],
        stickers: _doc.stickers,
      );
}
