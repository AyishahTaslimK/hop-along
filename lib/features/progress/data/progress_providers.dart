import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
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
