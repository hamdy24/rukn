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
import '../config/app_config.dart';

/// Root router — grows per milestone (see extras/IMPLEMENTATION_PLAN.md).
///
/// Guard (FR-AUTH-01): signed-out users go to /auth. When Supabase isn't
/// configured (tests, local shells) the guard is inert and / renders directly.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (!AppConfig.hasSupabaseConfig) return null;
      final signedIn = ref.read(currentUserProvider) != null;
      final onAuth = state.matchedLocation == '/auth';
      if (!signedIn && !onAuth) return '/auth';
      if (signedIn && onAuth) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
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
        path: '/inventory',
        name: 'inventory',
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/shopping',
        name: 'shopping',
        builder: (context, state) => const ShoppingScreen(),
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/activity',
        name: 'activity',
        builder: (context, state) => const ActivityScreen(),
      ),
    ],
  );

  // Re-run redirects whenever the session appears/disappears/refreshes.
  ref.listen(authStateChangesProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);

  return router;
});
