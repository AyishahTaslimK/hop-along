import 'doc_store.dart';

/// In-memory store for tests. Set [failWrites] to make writes throw.
class MemoryStore implements DocStore {
  MemoryStore([this.text]);

  String? text;
  bool failWrites = false;
  int writes = 0;
  String? corruptText;
  final List<String> corruptTags = [];

  @override
  Future<String?> read() async => text;

  @override
  Future<void> write(String value) async {
    if (failWrites) throw StorageException('write failed');
    writes++;
    text = value;
  }

  @override
  Future<void> keepCorrupt(String tag) async {
    corruptTags.add(tag);
    corruptText = text;
    text = null;
  }
}
