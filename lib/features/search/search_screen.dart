import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:taskflow/widgets/task_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  TaskPriority? _priority;
  String? _categoryId;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(taskRepositoryProvider);
    var results = repo.search(_query);
    if (_priority != null) {
      results = results.where((t) => t.priority == _priority).toList();
    }
    if (_categoryId != null) {
      results = results.where((t) => t.categoryId == _categoryId).toList();
    }
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search tasks, notes, tags...',
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                ...TaskPriority.values.map((p) => FilterChip(
                      label: Text(p.label),
                      selected: _priority == p,
                      onSelected: (_) => setState(
                        () => _priority = _priority == p ? null : p,
                      ),
                    )),
                ...categories.map((c) => FilterChip(
                      label: Text(c.name),
                      selected: _categoryId == c.id,
                      onSelected: (_) => setState(
                        () => _categoryId = _categoryId == c.id ? null : c.id,
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('No results'))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) =>
                        TaskTile(task: results[index]),
                  ),
          ),
        ],
      ),
    );
  }
}
