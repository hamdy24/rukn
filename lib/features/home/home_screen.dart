import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_providers.dart';
import '../../core/l10n/locale_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../spaces/spaces_providers.dart';

/// Dashboard: entry point to all feature screens.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final spaces = ref.watch(spacesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).appTitle),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(localeProvider.notifier).toggle(),
            child: Text(AppLocalizations.of(context).languageToggle),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user?.email != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Signed in as ${user!.email}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (spaces.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                spaces.first.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          _NavCard(
            icon: Icons.inventory_2_outlined,
            title: 'Inventory',
            subtitle: 'Stock status, priorities, quantities',
            onTap: () => context.go('/inventory'),
          ),
          _NavCard(
            icon: Icons.shopping_cart_outlined,
            title: 'Shopping',
            subtitle: 'What to buy next, with an estimated total',
            onTap: () => context.go('/shopping'),
          ),
          _NavCard(
            icon: Icons.receipt_long_outlined,
            title: 'History',
            subtitle: 'Price timeline and spending',
            onTap: () => context.go('/history'),
          ),
          _NavCard(
            icon: Icons.home_outlined,
            title: 'Spaces',
            subtitle: 'Switch, create, or join a shared space',
            onTap: () => context.go('/spaces'),
          ),
          _NavCard(
            icon: Icons.notifications_outlined,
            title: 'Activity',
            subtitle: 'What everyone did, and notification settings',
            onTap: () => context.go('/activity'),
          ),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
