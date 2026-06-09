import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/data/models/tag_model.dart';
import 'package:uuid/uuid.dart';

class TagRepository {
  TagRepository(this._db);

  final LocalDatabase _db;
  static const _uuid = Uuid();

  List<TagModel> getAll() => _db.getAllTags();

  Future<void> save(TagModel tag) => _db.saveTag(tag);

  Future<void> delete(String id) => _db.deleteTag(id);

  Future<List<String>> ensureTags(List<String> tagNames) async {
    final existing = getAll();
    final result = <String>[];
    for (final name in tagNames) {
      final trimmed = name.trim();
      if (trimmed.isEmpty) continue;
      final found = existing.where(
        (t) => t.name.toLowerCase() == trimmed.toLowerCase(),
      );
      if (found.isNotEmpty) {
        result.add(found.first.name);
      } else {
        final tag = TagModel(id: _uuid.v4(), name: trimmed);
        await save(tag);
        result.add(trimmed);
      }
    }
    return result;
  }
}
