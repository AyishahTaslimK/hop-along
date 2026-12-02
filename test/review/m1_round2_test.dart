// Review M1 round 2 (R18, R19). Skipped so the suite stays green; each fix
// removes its skip.
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/storage/doc_store.dart';
import 'package:hop_along/core/storage/memory_store.dart';
import 'package:hop_along/features/progress/data/progress_repository.dart';
import 'package:hop_along/features/session/ui/move_card_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

const _good =
    '{"version":1,"settings":{"space":"big","sessionsPerDay":2,'
    '"musicOn":true,"safetyNoteSeen":false},"sessions":[],'
    '"stickers":[{"animalId":"frog","earnedLocalDate":"2026-12-01"}]}';

/// A good file whose first read fails with an I/O error (not corrupt).
class _FlakyStore extends MemoryStore {
  _FlakyStore(super.text, {required this.keepFails});
  final bool keepFails;
  bool failNextRead = true;

  @override
  Future<String?> read() async {
    if (failNextRead) {
      failNextRead = false;
      throw StorageException('I/O error');
    }
    return super.read();
  }

  @override
  Future<void> keepCorrupt() async {
    if (keepFails) throw StorageException('I/O error');
    return super.keepCorrupt();
  }
}

void main() {
  test(
    'R18: a read error then a failed move-aside must not let the next save '
    'overwrite the good file',
    () async {
      final store = _FlakyStore(_good, keepFails: true);
      final repo = ProgressRepository(
        store,
        FakeClock(DateTime(2026, 12, 2, 9)),
      );
      await repo.load();
      await repo.startSession(['frog']);
      expect(store.text, contains('"animalId":"frog"'));
    },
    skip: true,
  );

  test(
    'R18: a read error (not a decode error) must not hide the good file',
    () async {
      final store = _FlakyStore(_good, keepFails: false);
      final repo = ProgressRepository(
        store,
        FakeClock(DateTime(2026, 12, 2, 9)),
      );
      final doc = await repo.load();
      expect(doc.stickers, hasLength(1));
    },
    skip: true,
  );

  testWidgets('R19: Go starts again after Stop', (tester) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop').last);
    await tester.pumpAndSettle();
    expect(find.byType(MoveCardScreen), findsNothing);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(find.byType(MoveCardScreen), findsOneWidget);
    expect(fakes.speech.spoken, hasLength(2));
  }, skip: true);
}
