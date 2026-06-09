import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/data/models/task_model.dart';

enum TaskSort { dueDate, priority, createdDate, updatedDate, alphabetical }

enum TaskFilter {
  all,
  today,
  tomorrow,
  thisWeek,
  thisMonth,
  completed,
  pending,
  overdue,
}

class TaskRepository {
  TaskRepository(this._db);

  final LocalDatabase _db;

  List<TaskModel> getAll({bool includeArchived = false, bool includeDrafts = false}) {
    return _db.getAllTasks().where((t) {
      if (!includeArchived && t.status == TaskStatus.archived) return false;
      if (!includeDrafts && t.isDraft) return false;
      return true;
    }).toList();
  }

  TaskModel? getById(String id) => _db.getTask(id);

  Future<void> save(TaskModel task) => _db.saveTask(task);

  Future<void> delete(String id) => _db.deleteTask(id);

  Future<void> complete(String id) async {
    final task = _db.getTask(id);
    if (task == null) return;
    await _db.saveTask(task.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
    ));
  }

  Future<void> archive(String id) async {
    final task = _db.getTask(id);
    if (task == null) return;
    await _db.saveTask(task.copyWith(status: TaskStatus.archived));
  }

  List<TaskModel> search(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return getAll();
    return getAll().where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.notes.toLowerCase().contains(q) ||
          t.tags.any((tag) => tag.toLowerCase().contains(q));
    }).toList();
  }

  List<TaskModel> filter({
    TaskFilter filter = TaskFilter.all,
    TaskPriority? priority,
    String? categoryId,
    String? tag,
    TaskStatus? status,
  }) {
    var tasks = getAll();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (filter) {
      case TaskFilter.today:
        tasks = tasks.where((t) => t.isDueToday).toList();
      case TaskFilter.tomorrow:
        final tomorrow = today.add(const Duration(days: 1));
        tasks = tasks.where((t) {
          if (t.dueDate == null) return false;
          final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
          return d == tomorrow;
        }).toList();
      case TaskFilter.thisWeek:
        final weekEnd = today.add(const Duration(days: 7));
        tasks = tasks.where((t) {
          if (t.dueDate == null) return false;
          final d = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
          return !d.isBefore(today) && d.isBefore(weekEnd);
        }).toList();
      case TaskFilter.thisMonth:
        tasks = tasks.where((t) {
          if (t.dueDate == null) return false;
          return t.dueDate!.year == now.year && t.dueDate!.month == now.month;
        }).toList();
      case TaskFilter.completed:
        tasks = tasks.where((t) => t.status == TaskStatus.completed).toList();
      case TaskFilter.pending:
        tasks = tasks
            .where((t) =>
                t.status == TaskStatus.pending ||
                t.status == TaskStatus.inProgress)
            .toList();
      case TaskFilter.overdue:
        tasks = tasks.where((t) => t.isOverdue).toList();
      case TaskFilter.all:
        break;
    }

    if (priority != null) {
      tasks = tasks.where((t) => t.priority == priority).toList();
    }
    if (categoryId != null) {
      tasks = tasks.where((t) => t.categoryId == categoryId).toList();
    }
    if (tag != null) {
      tasks = tasks.where((t) => t.tags.contains(tag)).toList();
    }
    if (status != null) {
      tasks = tasks.where((t) => t.status == status).toList();
    }

    return tasks;
  }

  List<TaskModel> sort(List<TaskModel> tasks, TaskSort sort) {
    final sorted = List<TaskModel>.from(tasks);
    switch (sort) {
      case TaskSort.dueDate:
        sorted.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
      case TaskSort.priority:
        sorted.sort(
            (a, b) => b.priority.sortOrder.compareTo(a.priority.sortOrder));
      case TaskSort.createdDate:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case TaskSort.updatedDate:
        sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case TaskSort.alphabetical:
        sorted.sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    }
    return sorted;
  }

  List<TaskModel> getArchived() =>
      _db.getAllTasks().where((t) => t.status == TaskStatus.archived).toList();

  List<TaskModel> getDrafts() =>
      _db.getAllTasks().where((t) => t.isDraft).toList();

  List<TaskModel> getByDate(DateTime date) {
    return getAll().where((t) {
      if (t.dueDate == null) return false;
      return t.dueDate!.year == date.year &&
          t.dueDate!.month == date.month &&
          t.dueDate!.day == date.day;
    }).toList();
  }

  Map<String, int> getDashboardStats() {
    final tasks = getAll();
    return {
      'total': tasks.length,
      'pending': tasks
          .where((t) =>
              t.status == TaskStatus.pending ||
              t.status == TaskStatus.inProgress)
          .length,
      'completed':
          tasks.where((t) => t.status == TaskStatus.completed).length,
      'overdue': tasks.where((t) => t.isOverdue).length,
      'today': tasks.where((t) => t.isDueToday).length,
    };
  }
}
