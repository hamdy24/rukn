import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../auth/auth_providers.dart';
import 'space_model.dart';
import 'spaces_providers.dart';

/// Space switcher + management (FR-SPC-01, 03, 04, 05).
class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final email = ref.watch(currentUserProvider)?.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Spaces')),
      body: Column(
        children: [
          // U9: the signed-in identity lives with space membership, not on
          // the home masthead.
          if (email != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                'Signed in as $email',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          Expanded(
            child: spacesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load spaces: $e')),
              data: (spaces) => spaces.isEmpty
                  ? _EmptyState(onCreate: () => _showSpaceActions(context, ref))
                  : _SpaceList(spaces: spaces),
            ),
          ),
        ],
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
    final created = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => const _CreateSpaceDialog(),
    );
    if (!context.mounted || created == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(spacesRepositoryProvider)
          .createSpace(name: created.$1, currency: created.$2);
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

/// Name + currency picker for a new space (NFR-02: EGP/SAR/USD per space).
/// Returns `(name, currency)` or null on cancel.
class _CreateSpaceDialog extends StatefulWidget {
  const _CreateSpaceDialog();

  @override
  State<_CreateSpaceDialog> createState() => _CreateSpaceDialogState();
}

class _CreateSpaceDialogState extends State<_CreateSpaceDialog> {
  final _nameController = TextEditingController();
  String _currency = kSpaceCurrencies.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New space'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: [
              for (final code in kSpaceCurrencies)
                DropdownMenuItem(
                  value: code,
                  // Show the symbol legend only when it differs from the
                  // code itself (money strings carry the explicit code).
                  child: Text(
                    currencySymbol(code) == code
                        ? code
                        : '$code (${currencySymbol(code)})',
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _currency = value);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(context, (name, _currency));
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return EmptyLedger(
      art: const CornerArt(),
      title: 'No spaces yet',
      body: 'A space is one shared home: its inventory, its list, its '
          'ledger. Create yours, or join your partner\u2019s with a '
          '6-character invite code.',
      action: FilledButton.icon(
        onPressed: onCreate,
        icon: const Icon(Icons.add),
        label: const Text('Create or join'),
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
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) const Icon(Icons.check),
              _SpaceMenu(space: space),
            ],
          ),
          onTap: () =>
              ref.read(lastActiveSpaceIdProvider.notifier).select(space.id),
        );
      },
    );
  }
}

/// Per-space actions (FR-SPC-05): owner gets manage-members + delete;
/// editors get leave. Actions hit RLS-gated repository methods.
class _SpaceMenu extends ConsumerWidget {
  const _SpaceMenu({required this.space});

  final Space space;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Space actions',
      onSelected: (action) => _handle(context, ref, action),
      itemBuilder: (_) => space.isOwner
          ? const [
              PopupMenuItem(
                value: 'manage',
                child: Text('Manage members'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete space'),
              ),
            ]
          : const [
              PopupMenuItem(
                value: 'leave',
                child: Text('Leave space'),
              ),
            ],
    );
  }

  Future<void> _handle(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(spacesRepositoryProvider);
    switch (action) {
      case 'manage':
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (_) => _ManageMembersDialog(spaceId: space.id),
        );
      case 'leave':
        final confirmed = await _confirm(
          context,
          title: 'Leave ${space.name}?',
          message: 'You will lose access until invited again.',
          confirmLabel: 'Leave',
        );
        if (!context.mounted || confirmed != true) return;
        try {
          await repo.leaveSpace(spaceId: space.id);
          ref.invalidate(spacesProvider);
        } catch (e) {
          messenger.showSnackBar(SnackBar(content: Text('$e')));
        }
      case 'delete':
        final confirmed = await _confirm(
          context,
          title: 'Delete ${space.name}?',
          message:
              'The space and all of its items and history will be removed '
              'for everyone. This cannot be undone.',
          confirmLabel: 'Delete',
        );
        if (!context.mounted || confirmed != true) return;
        try {
          await repo.deleteSpace(space.id);
          ref.invalidate(spacesProvider);
        } catch (e) {
          messenger.showSnackBar(SnackBar(content: Text('$e')));
        }
    }
  }

  Future<bool?> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}

/// Owner's member list: view everyone, remove anyone but themselves.
class _ManageMembersDialog extends ConsumerStatefulWidget {
  const _ManageMembersDialog({required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<_ManageMembersDialog> createState() =>
      _ManageMembersDialogState();
}

class _ManageMembersDialogState extends ConsumerState<_ManageMembersDialog> {
  late Future<List<SpaceMember>> _members;

  @override
  void initState() {
    super.initState();
    _members = ref.read(spacesRepositoryProvider).listMembers(widget.spaceId);
  }

  void _reload() {
    setState(() {
      _members =
          ref.read(spacesRepositoryProvider).listMembers(widget.spaceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final selfId = ref.read(authRepositoryProvider).currentUser?.id;
    return AlertDialog(
      title: const Text('Members'),
      content: SizedBox(
        width: 320,
        child: FutureBuilder<List<SpaceMember>>(
          future: _members,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Text('Could not load members: ${snapshot.error}');
            }
            final members = snapshot.data ?? const <SpaceMember>[];
            return ListView(
              shrinkWrap: true,
              children: [
                for (final m in members)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      m.isOwner ? Icons.star_outline : Icons.person_outline,
                    ),
                    title: Text(
                      m.displayName?.isNotEmpty == true
                          ? m.displayName!
                          : m.email ?? m.userId,
                    ),
                    subtitle: Text(m.isOwner ? 'Owner' : 'Editor'),
                    trailing: (m.isOwner || m.userId == selfId)
                        ? null
                        : IconButton(
                            tooltip: 'Remove member',
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: () => _remove(m),
                          ),
                  ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }

  Future<void> _remove(SpaceMember member) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(spacesRepositoryProvider).removeMember(
            spaceId: widget.spaceId,
            userId: member.userId,
          );
      ref.invalidate(spacesProvider);
      _reload();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
