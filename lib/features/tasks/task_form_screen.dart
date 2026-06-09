import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/data/models/task_model.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:uuid/uuid.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.taskId});

  final String? taskId;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagsController = TextEditingController();

  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.pending;
  RepeatType _repeat = RepeatType.none;
  String? _categoryId;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  DateTime? _reminderDate;
  TimeOfDay? _reminderTime;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTask());
  }

  void _loadTask() {
    if (widget.taskId != null) {
      final task = ref.read(taskRepositoryProvider).getById(widget.taskId!);
      if (task != null) {
        _titleController.text = task.title;
        _descController.text = task.description;
        _notesController.text = task.notes;
        _tagsController.text = task.tags.join(', ');
        _priority = task.priority;
        _status = task.status;
        _repeat = task.repeatType;
        _categoryId = task.categoryId;
        _dueDate = task.dueDate;
        if (task.dueTime != null) {
          final parts = task.dueTime!.split(':');
          _dueTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
        _reminderDate = task.reminderDate;
        if (task.reminderTime != null) {
          final parts = task.reminderTime!.split(':');
          _reminderTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      }
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(ValueChanged<DateTime?> onDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onDate(picked);
  }

  Future<void> _pickTime(ValueChanged<TimeOfDay?> onTime) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? TimeOfDay.now(),
    );
    if (picked != null) onTime(picked);
  }

  String? _formatTime(TimeOfDay? time) {
    if (time == null) return null;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _save({bool draft = false, bool saveAndNew = false}) async {
    if (!draft && !_formKey.currentState!.validate()) return;

    final tagNames = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final tags = await ref.read(tagRepositoryProvider).ensureTags(tagNames);

    final existing = widget.taskId != null
        ? ref.read(taskRepositoryProvider).getById(widget.taskId!)
        : null;

    final task = TaskModel(
      id: existing?.id ?? const Uuid().v4(),
      title: _titleController.text.trim().isEmpty
          ? 'Untitled Task'
          : _titleController.text.trim(),
      description: _descController.text.trim(),
      notes: _notesController.text.trim(),
      categoryId: _categoryId,
      tags: tags,
      dueDate: _dueDate,
      dueTime: _formatTime(_dueTime),
      reminderDate: _reminderDate ?? _dueDate,
      reminderTime: _formatTime(_reminderTime ?? _dueTime),
      priority: _priority,
      status: _status,
      repeatType: _repeat,
      isDraft: draft,
      createdAt: existing?.createdAt,
      updatedAt: DateTime.now(),
    );

    await ref.read(tasksProvider.notifier).save(task);

    if (!mounted) return;
    if (saveAndNew) {
      _titleController.clear();
      _descController.clear();
      _notesController.clear();
      _tagsController.clear();
      setState(() {
        _dueDate = null;
        _dueTime = null;
        _reminderDate = null;
        _reminderTime = null;
      });
      return;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final categories = ref.watch(categoriesProvider);
    final dateFormat = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.taskId == null ? 'New Task' : 'Edit Task'),
        actions: [
          TextButton(
            onPressed: () => _save(draft: true),
            child: const Text('Draft'),
          ),
          TextButton(
            onPressed: () => _save(),
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Name',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Title required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.sticky_note_2_outlined),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('None')),
                ...categories.map(
                  (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                ),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TaskPriority>(
              initialValue: _priority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: TaskPriority.values
                  .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                  .toList(),
              onChanged: (v) => setState(() => _priority = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<RepeatType>(
              initialValue: _repeat,
              decoration: const InputDecoration(
                labelText: 'Repeat',
                prefixIcon: Icon(Icons.repeat_rounded),
              ),
              items: RepeatType.values
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                  .toList(),
              onChanged: (v) => setState(() => _repeat = v!),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(_dueDate == null
                  ? 'Set Due Date'
                  : dateFormat.format(_dueDate!)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickDate((d) => setState(() => _dueDate = d)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time_rounded),
              title: Text(_dueTime == null
                  ? 'Set Due Time'
                  : _dueTime!.format(context)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickTime((t) => setState(() => _dueTime = t)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.alarm_outlined),
              title: Text(_reminderDate == null
                  ? 'Set Reminder'
                  : dateFormat.format(_reminderDate!)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickDate((d) => setState(() => _reminderDate = d)),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags (comma separated)',
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _save(saveAndNew: true),
                    child: const Text('Save & New'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
