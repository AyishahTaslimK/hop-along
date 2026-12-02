import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/storage/memory_store.dart';
import 'package:hop_along/features/progress/data/progress_repository.dart';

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
}
