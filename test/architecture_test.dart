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

  const plugins = [
    'path_provider',
    'flutter_tts',
    'audioplayers',
    'wakelock_plus',
    'flutter_volume_controller',
  ];
  bool importsPlugin(String line) =>
      line.startsWith('import') &&
      plugins.any((p) => line.contains('package:$p/'));
  bool importsIo(String line) =>
      line.startsWith('import') && line.contains('dart:io');

  test('R3: only core/clock calls DateTime.now()', () {
    final bad = <String>[];
    for (final f in files) {
      final path = norm(f.path);
      if (path.startsWith('lib/core/clock/')) continue;
      if (f.readAsStringSync().contains('DateTime.now()')) bad.add(path);
    }
    expect(bad, isEmpty);
  });

  test('R3: domain imports no Flutter, plugin or dart:io', () {
    final bad = <String>[];
    for (final f in files) {
      final path = norm(f.path);
      if (!RegExp(r'lib/features/\w+/domain/').hasMatch(path)) continue;
      for (final line in f.readAsLinesSync()) {
        if (line.startsWith('import') &&
            (line.contains('package:flutter') ||
                line.contains('material_ui') ||
                line.contains('cupertino_ui') ||
                importsPlugin(line) ||
                importsIo(line))) {
          bad.add('$path: $line');
        }
      }
    }
    expect(bad, isEmpty);
  });

  test('R3: ui imports no plugin and no dart:io', () {
    final bad = <String>[];
    for (final f in files) {
      final path = norm(f.path);
      if (!path.contains('/ui/')) continue;
      for (final line in f.readAsLinesSync()) {
        if (importsPlugin(line) || importsIo(line)) bad.add('$path: $line');
      }
    }
    expect(bad, isEmpty);
  });

  test('R3: no raw colours, font sizes or padding numbers outside theme', () {
    // Animal art sizes itself from the animal's size (proportional values
    // such as `size * 0.4`), which these patterns do not match.
    final patterns = {
      'Color(0x': RegExp(r'Color\(\s*0x'),
      'Colors.': RegExp(r'\bColors\.'),
      'fontSize: number': RegExp(r'fontSize:\s*\d'),
      'EdgeInsets number': RegExp(r'EdgeInsets\.\w+\(\s*(?:\w+:\s*)?\d'),
    };
    final bad = <String>[];
    for (final f in files) {
      final path = norm(f.path);
      if (path.startsWith('lib/core/theme/')) continue;
      final text = f.readAsStringSync();
      patterns.forEach((name, re) {
        if (re.hasMatch(text)) bad.add('$path: $name');
      });
    }
    expect(bad, isEmpty);
  });
}
