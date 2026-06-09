import 'package:hive_flutter/hive_flutter.dart';
import 'package:taskflow/core/constants/app_constants.dart';
import 'package:taskflow/data/models/app_settings.dart';
import 'package:taskflow/data/models/category_model.dart';
import 'package:taskflow/data/models/note_model.dart';
import 'package:taskflow/data/models/tag_model.dart';
import 'package:taskflow/data/models/task_model.dart';
import 'package:uuid/uuid.dart';

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  static const _settingsKey = 'app_settings';
  static const _statsKey = 'productivity_stats';

  late Box<Map> _tasksBox;
  late Box<Map> _categoriesBox;
  late Box<Map> _tagsBox;
  late Box<Map> _notesBox;
  late Box<Map> _settingsBox;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    _tasksBox = await Hive.openBox<Map>(AppConstants.hiveTasksBox);
    _categoriesBox = await Hive.openBox<Map>(AppConstants.hiveCategoriesBox);
    _tagsBox = await Hive.openBox<Map>(AppConstants.hiveTagsBox);
    _notesBox = await Hive.openBox<Map>(AppConstants.hiveNotesBox);
    _settingsBox = await Hive.openBox<Map>(AppConstants.hiveSettingsBox);
    await _seedDefaultCategories();
    _initialized = true;
  }

  Future<void> _seedDefaultCategories() async {
    if (_categoriesBox.isNotEmpty) return;
    const uuid = Uuid();
    for (final cat in AppConstants.defaultCategories) {
      final model = CategoryModel(
        id: uuid.v4(),
        name: cat['name'] as String,
        color: cat['color'] as int,
        icon: cat['icon'] as String,
        isDefault: true,
      );
      await _categoriesBox.put(model.id, model.toJson());
    }
  }

  // Tasks
  List<TaskModel> getAllTasks() {
    return _tasksBox.values
        .map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  TaskModel? getTask(String id) {
    final data = _tasksBox.get(id);
    if (data == null) return null;
    return TaskModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> saveTask(TaskModel task) async {
    await _tasksBox.put(task.id, task.toJson());
  }

  Future<void> deleteTask(String id) async {
    await _tasksBox.delete(id);
  }

  Future<void> saveTasks(List<TaskModel> tasks) async {
    final batch = <String, Map>{};
    for (final task in tasks) {
      batch[task.id] = task.toJson();
    }
    await _tasksBox.putAll(batch);
  }

  Future<void> clearTasks() async {
    await _tasksBox.clear();
  }

  // Categories
  List<CategoryModel> getAllCategories() {
    return _categoriesBox.values
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveCategory(CategoryModel category) async {
    await _categoriesBox.put(category.id, category.toJson());
  }

  Future<void> deleteCategory(String id) async {
    await _categoriesBox.delete(id);
  }

  // Tags
  List<TagModel> getAllTags() {
    return _tagsBox.values
        .map((e) => TagModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveTag(TagModel tag) async {
    await _tagsBox.put(tag.id, tag.toJson());
  }

  Future<void> deleteTag(String id) async {
    await _tagsBox.delete(id);
  }

  // Notes
  List<NoteModel> getAllNotes() {
    return _notesBox.values
        .map((e) => NoteModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveNote(NoteModel note) async {
    await _notesBox.put(note.id, note.toJson());
  }

  Future<void> deleteNote(String id) async {
    await _notesBox.delete(id);
  }

  // Settings
  AppSettings getSettings() {
    final data = _settingsBox.get(_settingsKey);
    if (data == null) return AppSettings();
    return AppSettings.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _settingsBox.put(_settingsKey, settings.toJson());
  }

  ProductivityStats getProductivityStats() {
    final data = _settingsBox.get(_statsKey);
    if (data == null) return ProductivityStats();
    return ProductivityStats.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> saveProductivityStats(ProductivityStats stats) async {
    await _settingsBox.put(_statsKey, stats.toJson());
  }

  Future<void> clearAll() async {
    await _tasksBox.clear();
    await _categoriesBox.clear();
    await _tagsBox.clear();
    await _notesBox.clear();
    await _settingsBox.clear();
    await _seedDefaultCategories();
  }
}
