/// Stores one text document (the progress JSON). Throws [StorageException].
abstract class DocStore {
  Future<String?> read();
  Future<void> write(String text);

  /// Moves an unreadable document aside (kept for a person to look at) so
  /// the next [read] returns null.
  Future<void> keepCorrupt(String tag);
}

class StorageException implements Exception {
  StorageException(this.message);
  final String message;

  @override
  String toString() => 'StorageException: $message';
}
