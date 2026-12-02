import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/daily_limit.dart';
import '../domain/progress_doc.dart';
import 'progress_repository.dart';

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) =>
      ProgressRepository(ref.watch(docStoreProvider), ref.watch(clockProvider)),
);

/// The progress doc: loads once, then follows every change.
final progressDocProvider = StreamProvider<ProgressDoc>((ref) async* {
  final repo = ref.watch(progressRepositoryProvider);
  yield await repo.load();
  yield* repo.changes;
});

/// Today's local day from the injected clock. It reads the clock again when
/// the doc changes, and when invalidated (app resume, home on top again).
final todayProvider = Provider<String>((ref) {
  ref.watch(progressDocProvider);
  return ref.read(clockProvider).localDate();
});

/// True when the daily limit is reached today: home shows the animals
/// asleep and no Go. Follows settings changes at once.
final restingProvider = Provider<bool>((ref) {
  final doc = ref.watch(progressDocProvider).value;
  if (doc == null) return false;
  return DailyLimit.isResting(doc, ref.watch(todayProvider));
});
