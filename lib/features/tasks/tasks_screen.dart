import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/data/repositories/task_repository.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:taskflow/widgets/task_tile.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.dueDate;
  TaskPriority? _priority;

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(taskRepositoryProvider);
    var tasks = repo.filter(filter: _filter, priority: _priority);
    tasks = repo.sort(tasks, _sort);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          PopupMenuButton<TaskSort>(
            icon: const Icon(Icons.sort_rounded),
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (context) => TaskSort.values
                .map((s) => PopupMenuItem(
                      value: s,
                      child: Text(_sortLabel(s)),
                    ))
                .toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: TaskFilter.values.map((f) {
                final selected = _filter == f;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(_filterLabel(f)),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text('No tasks found'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) =>
                        TaskTile(task: tasks[index]),
                  ),
          ),
        ],
      ),
    );
  }

  String _filterLabel(TaskFilter f) {
    switch (f) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.today:
        return 'Today';
      case TaskFilter.tomorrow:
        return 'Tomorrow';
      case TaskFilter.thisWeek:
        return 'This Week';
      case TaskFilter.thisMonth:
        return 'This Month';
      case TaskFilter.completed:
        return 'Completed';
      case TaskFilter.pending:
        return 'Pending';
      case TaskFilter.overdue:
        return 'Overdue';
    }
  }

  String _sortLabel(TaskSort s) {
    switch (s) {
      case TaskSort.dueDate:
        return 'Due Date';
      case TaskSort.priority:
        return 'Priority';
      case TaskSort.createdDate:
        return 'Created';
      case TaskSort.updatedDate:
        return 'Updated';
      case TaskSort.alphabetical:
        return 'A-Z';
    }
  }
}
