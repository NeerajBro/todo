import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/data/models/category_model.dart';
import 'package:taskflow/providers/app_providers.dart';
import 'package:uuid/uuid.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showEditor(context, ref),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(cat.color).withValues(alpha: 0.2),
                child: Icon(_iconFor(cat.icon), color: Color(cat.color)),
              ),
              title: Text(cat.name),
              subtitle: cat.isDefault ? const Text('Default') : null,
              trailing: cat.isDefault
                  ? null
                  : PopupMenuButton<String>(
                      onSelected: (action) async {
                        if (action == 'edit') {
                          _showEditor(context, ref, category: cat);
                        } else if (action == 'delete') {
                          await ref
                              .read(categoriesProvider.notifier)
                              .delete(cat.id);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'work':
        return Icons.work_outline;
      case 'business':
        return Icons.business_outlined;
      case 'shopping_cart':
        return Icons.shopping_cart_outlined;
      case 'favorite':
        return Icons.favorite_outline;
      case 'account_balance':
        return Icons.account_balance_outlined;
      case 'school':
        return Icons.school_outlined;
      default:
        return Icons.person_outline;
    }
  }

  Future<void> _showEditor(
    BuildContext context,
    WidgetRef ref, {
    CategoryModel? category,
  }) async {
    final nameController = TextEditingController(text: category?.name ?? '');
    var color = category?.color ?? 0xFF6366F1;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category == null ? 'New Category' : 'Edit Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                0xFF6366F1,
                0xFF3B82F6,
                0xFF10B981,
                0xFFF59E0B,
                0xFFEF4444,
                0xFFEC4899,
              ].map((c) {
                return GestureDetector(
                  onTap: () => color = c,
                  child: CircleAvatar(
                    backgroundColor: Color(c),
                    radius: 16,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final model = CategoryModel(
                id: category?.id ?? const Uuid().v4(),
                name: nameController.text.trim(),
                color: color,
                icon: category?.icon ?? 'label',
                isDefault: category?.isDefault ?? false,
                createdAt: category?.createdAt,
              );
              await ref.read(categoriesProvider.notifier).save(model);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
