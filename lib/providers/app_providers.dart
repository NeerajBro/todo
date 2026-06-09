import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/data/models/app_settings.dart';
import 'package:taskflow/data/models/category_model.dart';
import 'package:taskflow/data/models/note_model.dart';
import 'package:taskflow/data/models/task_model.dart';
import 'package:taskflow/data/repositories/category_repository.dart';
import 'package:taskflow/data/repositories/note_repository.dart';
import 'package:taskflow/data/repositories/tag_repository.dart';
import 'package:taskflow/data/repositories/task_repository.dart';
import 'package:taskflow/services/backup_service.dart';
import 'package:taskflow/services/home_widget_service.dart';
import 'package:taskflow/services/notification_service.dart';
import 'package:taskflow/services/productivity_service.dart';

final databaseProvider = Provider<LocalDatabase>((ref) {
  return LocalDatabase.instance;
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(ref.watch(databaseProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(databaseProvider));
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository(ref.watch(databaseProvider));
});

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  return TagRepository(ref.watch(databaseProvider));
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(databaseProvider));
});

final productivityServiceProvider = Provider<ProductivityService>((ref) {
  return ProductivityService(
    ref.watch(databaseProvider),
    ref.watch(taskRepositoryProvider),
  );
});

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  return HomeWidgetService(ref.watch(taskRepositoryProvider));
});

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(databaseProvider));
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._db) : super(_db.getSettings());

  final LocalDatabase _db;

  Future<void> update(AppSettings settings) async {
    state = settings;
    await _db.saveSettings(settings);
  }
}

final tasksProvider =
    StateNotifierProvider<TasksNotifier, List<TaskModel>>((ref) {
  return TasksNotifier(
    ref.watch(taskRepositoryProvider),
    ref.watch(notificationServiceProvider),
    ref.watch(productivityServiceProvider),
    ref.watch(homeWidgetServiceProvider),
  );
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

class TasksNotifier extends StateNotifier<List<TaskModel>> {
  TasksNotifier(
    this._repo,
    this._notifications,
    this._productivity,
    this._homeWidget,
  ) : super([]) {
    load();
  }

  final TaskRepository _repo;
  final NotificationService _notifications;
  final ProductivityService _productivity;
  final HomeWidgetService _homeWidget;

  void load() {
    state = _repo.sort(_repo.getAll(), TaskSort.dueDate);
  }

  Future<void> save(TaskModel task) async {
    await _repo.save(task);
    if (task.reminderDate != null || task.dueDate != null) {
      await _notifications.scheduleTaskReminder(task);
    }
    load();
    await _homeWidget.updateWidgets();
  }

  Future<void> delete(String id) async {
    await _notifications.cancelTaskReminder(id);
    await _repo.delete(id);
    load();
    await _homeWidget.updateWidgets();
  }

  Future<void> complete(String id) async {
    await _repo.complete(id);
    await _productivity.onTaskCompleted();
    await _notifications.cancelTaskReminder(id);
    load();
    await _homeWidget.updateWidgets();
  }

  Future<void> archive(String id) async {
    await _repo.archive(id);
    load();
    await _homeWidget.updateWidgets();
  }
}

final categoriesProvider =
    StateNotifierProvider<CategoriesNotifier, List<CategoryModel>>((ref) {
  return CategoriesNotifier(ref.watch(categoryRepositoryProvider));
});

class CategoriesNotifier extends StateNotifier<List<CategoryModel>> {
  CategoriesNotifier(this._repo) : super(_repo.getAll());

  final CategoryRepository _repo;

  Future<void> save(CategoryModel category) async {
    await _repo.save(category);
    state = _repo.getAll();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    state = _repo.getAll();
  }
}

final notesProvider =
    StateNotifierProvider<NotesNotifier, List<NoteModel>>((ref) {
  return NotesNotifier(ref.watch(noteRepositoryProvider));
});

class NotesNotifier extends StateNotifier<List<NoteModel>> {
  NotesNotifier(this._repo) : super(_repo.getAll());

  final NoteRepository _repo;

  Future<void> save(NoteModel note) async {
    await _repo.save(note);
    state = _repo.getAll();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    state = _repo.getAll();
  }
}

final dashboardStatsProvider = Provider<Map<String, int>>((ref) {
  ref.watch(tasksProvider);
  return ref.watch(taskRepositoryProvider).getDashboardStats();
});

final productivityScoreProvider = Provider<double>((ref) {
  ref.watch(tasksProvider);
  return ref.watch(productivityServiceProvider).calculateScore();
});

final productivityStatsProvider = Provider<ProductivityStats>((ref) {
  ref.watch(tasksProvider);
  return ref.watch(databaseProvider).getProductivityStats();
});
