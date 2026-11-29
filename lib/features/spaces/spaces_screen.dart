import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'space_model.dart';
import 'spaces_providers.dart';

/// Space switcher + management (FR-SPC-01, 03, 04, 05).
class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacesAsync = ref.watch(spacesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Spaces')),
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load spaces: $e')),
        data: (spaces) => spaces.isEmpty
            ? const _EmptyState()
            : _SpaceList(spaces: spaces),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSpaceActions(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showSpaceActions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add_home),
              title: const Text('Create a space'),
              onTap: () {
                Navigator.pop(sheetContext);
                _promptCreate(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.group_add),
              title: const Text('Join with invite code'),
              onTap: () {
                Navigator.pop(sheetContext);
                _promptJoin(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _promptCreate(BuildContext context, WidgetRef ref) async {
    final name = await _promptText(context, title: 'New space', label: 'Name');
    if (!context.mounted) return;
    if (name == null || name.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(spacesRepositoryProvider)
          .createSpace(name: name.trim());
      ref.invalidate(spacesProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _promptJoin(BuildContext context, WidgetRef ref) async {
    final code = await _promptText(
      context,
      title: 'Join a space',
      label: '6-character invite code',
    );
    if (!context.mounted) return;
    if (code == null || code.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(spacesRepositoryProvider).joinByCode(code: code);
      ref.invalidate(spacesProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Joined space')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<String?> _promptText(
    BuildContext context, {
    required String title,
    required String label,
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
          textCapitalization: TextCapitalization.characters,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.home_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            const Text(
              'No spaces yet.\nCreate one or join with an invite code.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SpaceList extends ConsumerWidget {
  const _SpaceList({required this.spaces});

  final List<Space> spaces;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastIdAsync = ref.watch(lastActiveSpaceIdProvider);

    return ListView.builder(
      itemCount: spaces.length,
      itemBuilder: (context, index) {
        final space = spaces[index];
        final selected = lastIdAsync.value == space.id;
        return ListTile(
          leading: Icon(
            space.isOwner ? Icons.home : Icons.group,
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
          title: Text(space.name),
          subtitle: Text(space.isOwner ? 'Owner' : 'Editor'),
          trailing: selected ? const Icon(Icons.check) : null,
          onTap: () =>
              ref.read(lastActiveSpaceIdProvider.notifier).select(space.id),
        );
      },
    );
  }
}
