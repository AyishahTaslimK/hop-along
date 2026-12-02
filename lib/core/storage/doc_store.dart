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

/// The document exists but its bytes are not valid text. Unlike
/// [StorageException] (an I/O error that says nothing about the file), this
/// means the file itself is damaged and should be kept aside.
class CorruptDocException implements Exception {
  CorruptDocException(this.message);
  final String message;

  @override
  String toString() => 'CorruptDocException: $message';
}
