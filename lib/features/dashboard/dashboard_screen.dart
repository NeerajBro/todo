import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/data/repositories/task_repository.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:taskflow/widgets/stat_card.dart';
import 'package:taskflow/widgets/task_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final score = ref.watch(productivityScoreProvider);
    final streak = ref.watch(productivityStatsProvider);
    final tasks = ref.watch(tasksProvider);
    final todayTasks = ref.read(taskRepositoryProvider).filter(
          filter: TaskFilter.today,
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(tasksProvider.notifier).load(),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Card(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.tertiary,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Productivity Score',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${score.round()}%',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: score / 100,
                        backgroundColor: Colors.white24,
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${streak.currentDailyStreak} day streak · Best: ${streak.longestDailyStreak}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  SizedBox(
                    width: 140,
                    child: StatCard(
                      title: 'Total',
                      value: '${stats['total'] ?? 0}',
                      icon: Icons.list_alt_rounded,
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: StatCard(
                      title: 'Pending',
                      value: '${stats['pending'] ?? 0}',
                      icon: Icons.pending_actions_rounded,
                      color: Colors.orange,
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: StatCard(
                      title: 'Completed',
                      value: '${stats['completed'] ?? 0}',
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: StatCard(
                      title: 'Overdue',
                      value: '${stats['overdue'] ?? 0}',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Tasks",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/tasks'),
                    child: const Text('See all'),
                  ),
                ],
              ),
            ),
            if (todayTasks.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No tasks for today. Enjoy!')),
              )
            else
              ...todayTasks.take(5).map((t) => TaskTile(task: t)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _QuickAction(
                    icon: Icons.mic_rounded,
                    label: 'Voice Task',
                    onTap: () => context.push('/voice'),
                  ),
                  _QuickAction(
                    icon: Icons.category_outlined,
                    label: 'Categories',
                    onTap: () => context.push('/categories'),
                  ),
                  _QuickAction(
                    icon: Icons.archive_outlined,
                    label: 'Archived',
                    onTap: () => context.push('/archived'),
                  ),
                  _QuickAction(
                    icon: Icons.backup_outlined,
                    label: 'Backup',
                    onTap: () => context.push('/backup'),
                  ),
                ],
              ),
            ),
            if (tasks.where((t) => t.isOverdue).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Overdue',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                ),
              ),
              ...tasks
                  .where((t) => t.isOverdue)
                  .take(3)
                  .map((t) => TaskTile(task: t)),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
