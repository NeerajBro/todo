import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:taskflow/data/models/note_model.dart';
import 'package:taskflow/providers/app_providers.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/note/new'),
          ),
        ],
      ),
      body: notes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.note_add_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  const Text('No notes yet'),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.push('/note/new'),
                    icon: const Icon(Icons.add),
                    label: const Text('Create Note'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return _NoteCard(note: note);
              },
            ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat.MMMd();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: note.isPinned
            ? const Icon(Icons.push_pin_rounded, size: 20)
            : null,
        title: Text(
          note.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          note.content.isEmpty
              ? dateFormat.format(note.updatedAt)
              : note.content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (action) async {
            switch (action) {
              case 'pin':
                await ref.read(notesProvider.notifier).save(
                      note.copyWith(isPinned: !note.isPinned),
                    );
              case 'archive':
                await ref.read(notesProvider.notifier).save(
                      note.copyWith(isArchived: true),
                    );
              case 'delete':
                await ref.read(notesProvider.notifier).delete(note.id);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'pin',
              child: Text(note.isPinned ? 'Unpin' : 'Pin'),
            ),
            const PopupMenuItem(value: 'archive', child: Text('Archive')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: () => context.push('/note/${note.id}'),
      ),
    );
  }
}
