import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:taskflow/widgets/task_tile.dart';

class ArchivedScreen extends ConsumerWidget {
  const ArchivedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archived = ref.watch(taskRepositoryProvider).getArchived();

    return Scaffold(
      appBar: AppBar(title: const Text('Archived Tasks')),
      body: archived.isEmpty
          ? const Center(child: Text('No archived tasks'))
          : ListView.builder(
              itemCount: archived.length,
              itemBuilder: (context, index) =>
                  TaskTile(task: archived[index]),
            ),
    );
  }
}
