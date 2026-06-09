import 'package:home_widget/home_widget.dart';
import 'package:taskflow/data/repositories/task_repository.dart';

class HomeWidgetService {
  HomeWidgetService(this._taskRepo);

  final TaskRepository _taskRepo;

  static const _androidWidgetName = 'TaskFlowWidget';

  Future<void> init() async {
    await HomeWidget.setAppGroupId('group.com.taskflow.widget');
    await HomeWidget.registerInteractivityCallback(_backgroundCallback);
  }

  Future<void> updateWidgets() async {
    final stats = _taskRepo.getDashboardStats();
    final todayTasks = _taskRepo.filter(filter: TaskFilter.today);

    await HomeWidget.saveWidgetData<int>('today_count', stats['today'] ?? 0);
    await HomeWidget.saveWidgetData<int>('pending_count', stats['pending'] ?? 0);
    await HomeWidget.saveWidgetData<String>(
      'today_tasks',
      todayTasks.take(5).map((t) => t.title).join('|'),
    );

    await HomeWidget.updateWidget(
      name: _androidWidgetName,
      androidName: _androidWidgetName,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> _backgroundCallback(Uri? uri) async {
    if (uri?.host == 'add_task') {
      await HomeWidget.saveWidgetData<String>('action', 'add_task');
    }
  }
}
