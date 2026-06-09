import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/data/models/note_model.dart';
import 'package:taskflow/data/models/task_model.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:uuid/uuid.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId});

  final String? noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  NoteType _type = NoteType.richText;
  List<ChecklistItem> _checklist = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.noteId != null) {
        final note = ref.read(noteRepositoryProvider).getById(widget.noteId!);
      if (note != null) {
        _titleController.text = note.title;
        _contentController.text = note.content;
        _type = note.type;
        _checklist = List.from(note.checklistItems);
        setState(() {});
      }
    }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final existing = widget.noteId != null
        ? ref.read(noteRepositoryProvider).getById(widget.noteId!)
        : null;

    final note = NoteModel(
      id: existing?.id ?? const Uuid().v4(),
      title: _titleController.text.trim().isEmpty
          ? 'Untitled Note'
          : _titleController.text.trim(),
      content: _contentController.text.trim(),
      type: _type,
      checklistItems: _checklist,
      createdAt: existing?.createdAt,
      updatedAt: DateTime.now(),
    );

    await ref.read(notesProvider.notifier).save(note);
    if (mounted) context.pop();
  }

  Future<void> _convertToTask() async {
    await _save();
    final task = TaskModel(
      id: const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _contentController.text.trim(),
      notes: _type == NoteType.checklist
          ? _checklist.map((c) => '${c.isChecked ? "✓" : "○"} ${c.text}').join('\n')
          : '',
    );
    await ref.read(tasksProvider.notifier).save(task);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Converted to task')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.noteId == null ? 'New Note' : 'Edit Note'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'convert') _convertToTask();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'convert',
                child: Text('Convert to Task'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _save,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<NoteType>(
            segments: const [
              ButtonSegment(
                value: NoteType.richText,
                label: Text('Text'),
                icon: Icon(Icons.notes),
              ),
              ButtonSegment(
                value: NoteType.checklist,
                label: Text('Checklist'),
                icon: Icon(Icons.checklist),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            style: Theme.of(context).textTheme.headlineSmall,
            decoration: const InputDecoration(
              hintText: 'Title',
              border: InputBorder.none,
            ),
          ),
          if (_type == NoteType.richText)
            TextField(
              controller: _contentController,
              maxLines: null,
              minLines: 10,
              decoration: const InputDecoration(
                hintText: 'Start writing...',
                border: InputBorder.none,
              ),
            )
          else ...[
            ..._checklist.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              return CheckboxListTile(
                value: item.isChecked,
                onChanged: (v) {
                  setState(() {
                    _checklist[i] = item.copyWith(isChecked: v ?? false);
                  });
                },
                title: Text(item.text),
              );
            }),
            TextButton.icon(
              onPressed: () async {
                final controller = TextEditingController();
                final text = await showDialog<String>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Add item'),
                    content: TextField(controller: controller),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, controller.text),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                );
                if (text != null && text.isNotEmpty) {
                  setState(() => _checklist.add(ChecklistItem(text: text)));
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Add item'),
            ),
          ],
        ],
      ),
    );
  }
}
