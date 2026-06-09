import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/data/models/category_model.dart';

class CategoryRepository {
  CategoryRepository(this._db);

  final LocalDatabase _db;

  List<CategoryModel> getAll() => _db.getAllCategories();

  CategoryModel? getById(String id) {
    try {
      return getAll().firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(CategoryModel category) => _db.saveCategory(category);

  Future<void> delete(String id) => _db.deleteCategory(id);
}
