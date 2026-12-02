/// Stores one text document (the progress JSON). Throws [StorageException].
abstract class DocStore {
  Future<String?> read();
  Future<void> write(String text);
}

class StorageException implements Exception {
  StorageException(this.message);
  final String message;

  @override
  String toString() => 'StorageException: $message';
}
