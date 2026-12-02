import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/storage/json_file_store.dart';
import 'package:hop_along/core/storage/memory_store.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

ProgressDoc sample() => const ProgressDoc(
  settings: Settings(space: Space.small, sessionsPerDay: 3, musicOn: false),
  sessions: [
    Session(
      id: 's-1',
      localDate: '2026-12-02',
      moves: [
        SessionMove('frog', MoveResult.done),
        SessionMove('owl', MoveResult.skipped),
        SessionMove('bear'),
      ],
      finishedAt: '2026-12-02T10:00:00.000',
    ),
  ],
  stickers: [Sticker('frog', '2026-12-02')],
);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('hop_store'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('memory and file stores round-trip a doc', () async {
    final text = jsonEncode(sample().toJson());
    final file = JsonFileStore(File('${dir.path}/hop_along.json'));
    for (final store in [MemoryStore(), file]) {
      expect(await store.read(), isNull);
      await store.write(text);
      final back = ProgressDoc.fromJson(
        jsonDecode((await store.read())!) as Map<String, dynamic>,
      );
      expect(back.toJson(), sample().toJson());
    }
  });

  test('file store writes tmp then renames', () async {
    final steps = <String>[];
    final path = '${dir.path}/hop_along.json';
    final store = JsonFileStore(File(path), trace: steps.add);
    await store.write('{"a":1}');
    expect(steps, ['write-tmp', 'rename']);
    expect(File('$path.tmp').existsSync(), isFalse);
    expect(File(path).readAsStringSync(), '{"a":1}');
  });

  test(
    "file store keeps a corrupt file as hop_along.corrupt.123.json",
    () async {
      final path = "${dir.path}/hop_along.json";
      File(path).writeAsStringSync("garbage");
      final store = JsonFileStore(File(path));
      await store.keepCorrupt("123");
      expect(File(path).existsSync(), isFalse);
      expect(
        File("${dir.path}/hop_along.corrupt.123.json").readAsStringSync(),
        "garbage",
      );
      expect(await store.read(), isNull);
    },
  );
}
