import 'dart:io';

import 'package:flutter/foundation.dart';

import 'doc_store.dart';

/// Writes to `<name>.tmp`, flushes, then renames over the real file.
class JsonFileStore implements DocStore {
  JsonFileStore(this.file, {@visibleForTesting this.trace});

  final File file;
  final void Function(String step)? trace;

  File get _tmp => File('${file.path}.tmp');

  @override
  Future<String?> read() async {
    try {
      if (!await file.exists()) return null;
      return await file.readAsString();
    } on FileSystemException catch (e) {
      throw StorageException(e.message);
    }
  }

  @override
  Future<void> write(String text) async {
    try {
      await file.parent.create(recursive: true);
      trace?.call('write-tmp');
      await _tmp.writeAsString(text, flush: true);
      trace?.call('rename');
      await _tmp.rename(file.path);
    } on FileSystemException catch (e) {
      throw StorageException(e.message);
    }
  }

  /// `hop_along.json` becomes `hop_along.corrupt.<tag>.json` next to it.
  @override
  Future<void> keepCorrupt(String tag) async {
    try {
      final base = file.path.endsWith('.json')
          ? file.path.substring(0, file.path.length - 5)
          : file.path;
      await file.rename('$base.corrupt.$tag.json');
    } on FileSystemException catch (e) {
      throw StorageException(e.message);
    }
  }
}
