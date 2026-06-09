import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/data/models/note_model.dart';

class NoteRepository {
  NoteRepository(this._db);

  final LocalDatabase _db;

  List<NoteModel> getAll({bool includeArchived = false}) {
    return _db.getAllNotes().where((n) {
      if (!includeArchived && n.isArchived) return false;
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
  }

  NoteModel? getById(String id) {
    try {
      return _db.getAllNotes().firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(NoteModel note) => _db.saveNote(note);

  Future<void> delete(String id) => _db.deleteNote(id);

  List<NoteModel> search(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return getAll();
    return getAll().where((n) {
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q);
    }).toList();
  }
}
