import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/inventory/inventory_screen.dart';
import '../../features/notifications/activity_screen.dart';
import '../../features/shopping/shopping_screen.dart';
import '../../features/spaces/spaces_screen.dart';
import '../../features/walkthrough/walkthrough_providers.dart';
import '../../features/walkthrough/walkthrough_screen.dart';
import '../config/app_config.dart';
import '../shell/app_shell.dart';

/// Root router — ledger shell (M0–M7 history in extras/IMPLEMENTATION_PLAN.md).
///
/// Guards, in order:
/// 1. First-run walkthrough (FR onboarding): seen flag from
///    [walkthroughSeenProvider]; /welcome stays reachable for replay.
/// 2. Auth (FR-AUTH-01): signed-out users go to /auth. When Supabase isn't
///    configured (tests, local shells) the guard is inert.
///
/// Four ledger destinations live in one [StatefulShellRoute] so tab state
/// (scroll, filters) survives switching — Material 3 bottom navigation.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final location = state.matchedLocation;

      final seen = ref.read(walkthroughSeenProvider).value ?? false;
      if (!seen && location != '/welcome') return '/welcome';
      if (location == '/welcome') return null; // intro exempt from auth guard

      if (!AppConfig.hasSupabaseConfig) return null;
      final signedIn = ref.read(currentUserProvider) != null;
      if (!signedIn && location != '/auth') return '/auth';
      if (signedIn && location == '/auth') return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WalkthroughScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/inventory',
              name: 'inventory',
              builder: (context, state) => const InventoryScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/shopping',
              name: 'shopping',
              builder: (context, state) => const ShoppingScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/history',
              name: 'history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/spaces',
        name: 'spaces',
        builder: (context, state) => const SpacesScreen(),
      ),
      GoRoute(
        path: '/activity',
        name: 'activity',
        builder: (context, state) => const ActivityScreen(),
      ),
    ],
  );

  // Re-run redirects whenever the session appears/disappears/refreshes.
  ref.listen(authStateChangesProvider, (_, _) {
    // Invalidate explicitly: the auth listener can run before the changed
    // provider marks its dependents dirty, and the guard would otherwise
    // read the previous (stale) user.
    ref.invalidate(currentUserProvider);
    router.refresh();
  });
  // Re-run when the walkthrough flag resolves (first frame) or on replay.
  ref.listen(walkthroughSeenProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);

  return router;
});
