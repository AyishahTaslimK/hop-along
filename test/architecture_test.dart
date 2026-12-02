import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// docs/ARCHITECTURE.md rules, checked on the import lines.
void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));
  String norm(String p) => p.replaceAll(r'\', '/');

  test('R7: features do not import another feature ui or data', () {
    final bad = <String>[];
    for (final f in files) {
      final path = norm(f.path);
      final m = RegExp(r'lib/features/(\w+)/').firstMatch(path);
      if (m == null) continue;
      for (final line in f.readAsLinesSync()) {
        final i = RegExp(r"import '(?:\.\./)+(\w+)/(ui|data)/")
            .firstMatch(line);
        if (i == null) continue;
        final to = i.group(1);
        // moves and progress are shared by every feature.
        if (to != m.group(1) && to != 'progress' && to != 'moves') {
          bad.add('$path: $line');
        }
      }
    }
    expect(bad, isEmpty);
  });

  test('R11: ui never imports the store', () {
    final bad = <String>[];
    for (final f in files) {
      final path = norm(f.path);
      if (!path.contains('/ui/')) continue;
      for (final line in f.readAsLinesSync()) {
        if (line.contains('core/storage/')) bad.add('$path: $line');
      }
    }
    expect(bad, isEmpty);
  });
}
