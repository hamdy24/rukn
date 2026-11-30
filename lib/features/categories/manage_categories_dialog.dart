import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'categories_providers.dart';
import 'category.dart';

/// Create / rename / delete categories for a space (FR-CAT-02).
/// Seeded defaults can be renamed but not deleted (matches their role as
/// the household baseline — DB has no guard, the UI simply hides delete).
class ManageCategoriesDialog extends ConsumerWidget {
  const ManageCategoriesDialog({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider(spaceId));

    return AlertDialog(
      title: const Text('Categories'),
      content: SizedBox(
        width: 320,
        child: categoriesAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('Could not load categories: $e'),
          data: (categories) => categories.isEmpty
              ? const Text('No categories yet.')
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in categories)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          backgroundColor: _hexColor(c.color),
                          radius: 10,
                        ),
                        title: Text(c.name),
                        subtitle: Text(c.isDefault ? 'Default' : 'Custom'),
                        trailing: c.isDefault
                            ? null
                            : IconButton(
                                tooltip: 'Delete category',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _delete(context, ref, c),
                              ),
                        onTap: () => _rename(context, ref, c),
                      ),
                  ],
                ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
        FilledButton.icon(
          onPressed: () => _add(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ],
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = await _prompt(context, title: 'New category', initial: '');
    if (!context.mounted || name == null || name.trim().isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(categoriesRepositoryProvider)
          .create(spaceId: spaceId, name: name);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final name = await _prompt(
      context,
      title: 'Rename category',
      initial: category.name,
    );
    if (!context.mounted || name == null || name.trim().isEmpty) return;
    if (name.trim() == category.name) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(categoriesRepositoryProvider)
          .rename(categoryId: category.id, name: name);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(categoriesRepositoryProvider).delete(category.id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<String?> _prompt(
    BuildContext context, {
    required String title,
    required String initial,
  }) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Color _hexColor(String hex) {
    final value = hex.replaceFirst('#', '');
    final parsed = int.tryParse(
      value.length == 6 ? 'FF$value' : value,
      radix: 16,
    );
    return parsed == null ? const Color(0xFF3D5A80) : Color(parsed);
  }
}
