import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/providers/app_providers.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backup = ref.watch(backupServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.file_upload_outlined),
                title: const Text('Export JSON'),
                subtitle: const Text('Full backup of all data'),
                onTap: () async {
                  await backup.shareJsonBackup();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Backup exported')),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.table_chart_outlined),
                title: const Text('Export CSV'),
                subtitle: const Text('Export tasks as spreadsheet'),
                onTap: () async {
                  final path = await backup.exportCsvToFile();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Saved to $path')),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.file_download_outlined),
                title: const Text('Import JSON'),
                subtitle: const Text('Restore from backup file'),
                onTap: () async {
                  final success = await backup.importFromFile();
                  if (context.mounted) {
                    if (success) {
                      ref.read(tasksProvider.notifier).load();
                      ref.invalidate(categoriesProvider);
                      ref.invalidate(notesProvider);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Restore complete')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Import cancelled')),
                      );
                    }
                  }
                },
              ),
            ),
            const Spacer(),
            Text(
              'Backups are stored locally. TaskFlow never syncs to the cloud.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
