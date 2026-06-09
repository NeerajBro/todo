import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/data/models/task_model.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:taskflow/services/voice_parser_service.dart';
import 'package:taskflow/services/voice_service.dart';
import 'package:uuid/uuid.dart';

class VoiceTaskScreen extends ConsumerStatefulWidget {
  const VoiceTaskScreen({super.key});

  @override
  ConsumerState<VoiceTaskScreen> createState() => _VoiceTaskScreenState();
}

class _VoiceTaskScreenState extends ConsumerState<VoiceTaskScreen> {
  final _voice = VoiceService.instance;
  final _parser = VoiceParserService.instance;
  String _transcript = '';
  ParsedVoiceTask? _parsed;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _voice.initSpeech();
  }

  Future<void> _toggleListen() async {
    if (_listening) {
      await _voice.stopListening();
      setState(() {
        _listening = false;
        _parsed = _parser.parse(_transcript);
      });
      return;
    }

    setState(() {
      _listening = true;
      _transcript = '';
      _parsed = null;
    });

    final locale = ref.read(settingsProvider).speechLanguage;
    await _voice.listen(
      localeId: locale,
      onResult: (text) => setState(() => _transcript = text),
    );
  }

  Future<void> _save() async {
    if (_parsed == null) return;

    String? categoryId;
    if (_parsed!.categoryHint != null) {
      final cats = ref.read(categoriesProvider);
      final match = cats.where(
        (c) =>
            c.name.toLowerCase() == _parsed!.categoryHint!.toLowerCase(),
      );
      if (match.isNotEmpty) categoryId = match.first.id;
    }

    final task = TaskModel(
      id: const Uuid().v4(),
      title: _parsed!.title,
      dueDate: _parsed!.dueDate,
      dueTime: _parsed!.dueTime,
      reminderDate: _parsed!.dueDate,
      reminderTime: _parsed!.dueTime,
      priority: _parsed!.priority,
      categoryId: categoryId,
    );

    await ref.read(tasksProvider.notifier).save(task);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task created from voice')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Voice Task')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _listening ? 140 : 120,
                      height: _listening ? 140 : 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primaryContainer,
                        boxShadow: _listening
                            ? [
                                BoxShadow(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.3),
                                  blurRadius: 24,
                                  spreadRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        Icons.mic_rounded,
                        size: 48,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _listening ? 'Listening...' : 'Tap to speak',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try: "Call client tomorrow at 10 AM"',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    if (_transcript.isNotEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            _transcript,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    if (_parsed != null) ...[
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Confirm Task',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _ConfirmRow('Title', _parsed!.title),
                              if (_parsed!.dueDate != null)
                                _ConfirmRow(
                                  'Date',
                                  '${_parsed!.dueDate!.day}/${_parsed!.dueDate!.month}/${_parsed!.dueDate!.year}',
                                ),
                              if (_parsed!.dueTime != null)
                                _ConfirmRow('Time', _parsed!.dueTime!),
                              _ConfirmRow('Priority', _parsed!.priority.label),
                              if (_parsed!.categoryHint != null)
                                _ConfirmRow('Category', _parsed!.categoryHint!),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _toggleListen,
                    icon: Icon(_listening ? Icons.stop : Icons.mic),
                    label: Text(_listening ? 'Stop' : 'Start'),
                  ),
                ),
                if (_parsed != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  const _ConfirmRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
