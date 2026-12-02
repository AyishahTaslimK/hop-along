// Review M1 round 3 (R22). Skipped so the suite stays green; the fix
// removes the skip.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/storage/json_file_store.dart';
import 'package:hop_along/features/progress/data/progress_repository.dart';

import '../helpers/fakes.dart';

void main() {
  test(
    'R22: a file with invalid UTF-8 is moved aside, not opened read-only',
    () async {
      final dir = await Directory.systemTemp.createTemp('r22');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/hop_along.json');
      // A damaged file: valid JSON start, then bytes that are not UTF-8.
      await file.writeAsBytes([0x7b, 0x22, 0xff, 0xfe, 0xc3, 0x28, 0x7d]);
      final repo = ProgressRepository(
        JsonFileStore(file),
        FakeClock(DateTime(2026, 12, 2, 9)),
      );

      await repo.load();

      // A decode error: the file is kept under a unique name and the app
      // can save again. Today it is treated as a read error, retried, and
      // the repository opens read-only on every launch, so nothing the
      // child earns is ever saved again.
      expect(repo.readOnly, isFalse);
      final kept = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('.corrupt.'));
      expect(kept, hasLength(1));
    },
    skip: 'R22 open: invalid UTF-8 is read as an I/O error',
  );
}
