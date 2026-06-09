import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/data/datasources/local_database.dart';
import 'package:taskflow/data/repositories/task_repository.dart';

class ProductivityService {
  ProductivityService(this._db, this._taskRepo);

  final LocalDatabase _db;
  final TaskRepository _taskRepo;

  double calculateScore() {
    final tasks = _taskRepo.getAll();
    if (tasks.isEmpty) return 100;

    final completed =
        tasks.where((t) => t.status == TaskStatus.completed).length;
    final overdue = tasks.where((t) => t.isOverdue).length;
    final total = tasks.length;

    final completionRate = completed / total;
    final overduePenalty = overdue / total;
    final stats = _db.getProductivityStats();
    final streakBonus = (stats.currentDailyStreak * 2).clamp(0, 20) / 100;
    final settings = _db.getSettings();
    final todayCompleted = _completedTodayCount();
    final goalRate = settings.dailyTaskGoal > 0
        ? (todayCompleted / settings.dailyTaskGoal).clamp(0.0, 1.0)
        : 1.0;

    final score = ((completionRate * 40) +
            (goalRate * 30) +
            (streakBonus * 100 * 0.2) -
            (overduePenalty * 30))
        .clamp(0, 100);

    return score.toDouble();
  }

  int _completedTodayCount() {
    final now = DateTime.now();
    return _taskRepo.getAll().where((t) {
      if (t.completedAt == null) return false;
      return t.completedAt!.year == now.year &&
          t.completedAt!.month == now.month &&
          t.completedAt!.day == now.day;
    }).length;
  }

  Future<void> onTaskCompleted() async {
    final stats = _db.getProductivityStats();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    var streak = stats.currentDailyStreak;
    if (stats.lastCompletionDate == null) {
      streak = 1;
    } else {
      final last = DateTime(
        stats.lastCompletionDate!.year,
        stats.lastCompletionDate!.month,
        stats.lastCompletionDate!.day,
      );
      final diff = today.difference(last).inDays;
      if (diff == 0) {
        // same day
      } else if (diff == 1) {
        streak++;
      } else {
        streak = 1;
      }
    }

    await _db.saveProductivityStats(stats.copyWith(
      currentDailyStreak: streak,
      longestDailyStreak:
          streak > stats.longestDailyStreak ? streak : stats.longestDailyStreak,
      lastCompletionDate: now,
    ));
  }

  Map<String, List<Map<String, dynamic>>> getChartData() {
    final tasks = _taskRepo.getAll();
    final now = DateTime.now();

    final weekly = <Map<String, dynamic>>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      final count = tasks.where((t) {
        if (t.completedAt == null) return false;
        return t.completedAt!.year == day.year &&
            t.completedAt!.month == day.month &&
            t.completedAt!.day == day.day;
      }).length;
      weekly.add({'day': day.weekday, 'count': count});
    }

    final monthly = <Map<String, dynamic>>[];
    for (var i = 29; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      final count = tasks.where((t) {
        if (t.completedAt == null) return false;
        return t.completedAt!.year == day.year &&
            t.completedAt!.month == day.month &&
            t.completedAt!.day == day.day;
      }).length;
      monthly.add({'day': day.day, 'count': count});
    }

    final categoryBreakdown = <String, int>{};
    for (final t in tasks.where((t) => t.status == TaskStatus.completed)) {
      final key = t.categoryId ?? 'uncategorized';
      categoryBreakdown[key] = (categoryBreakdown[key] ?? 0) + 1;
    }

    final priorityBreakdown = <String, int>{};
    for (final p in TaskPriority.values) {
      priorityBreakdown[p.name] =
          tasks.where((t) => t.priority == p).length;
    }

    return {
      'weekly': weekly,
      'monthly': monthly,
      'category': categoryBreakdown.entries
          .map((e) => {'id': e.key, 'count': e.value})
          .toList(),
      'priority': priorityBreakdown.entries
          .map((e) => {'name': e.key, 'count': e.value})
          .toList(),
    };
  }
}
