import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/history/price_history_screen.dart';
import '../../features/history/record_details_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/inventory/add_item_screen.dart';
import '../../features/inventory/edit_item_screen.dart';
import '../../features/inventory/inventory_screen.dart';
import '../../features/inventory/item_details_screen.dart';
import '../../features/notifications/activity_screen.dart';
import '../../features/notifications/notification_prefs_screen.dart';
import '../../features/settings/edit_profile_screen.dart';
import '../../features/settings/language_appearance_screen.dart';
import '../../features/settings/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shopping/shopping_screen.dart';
import '../../features/spaces/create_space_screen.dart';
import '../../features/spaces/edit_space_screen.dart';
import '../../features/spaces/invite_members_screen.dart';
import '../../features/spaces/join_space_screen.dart';
import '../../features/spaces/membership_screen.dart';
import '../../features/spaces/space_details_screen.dart';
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inventory',
                name: 'inventory',
                builder: (context, state) => const InventoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shopping',
                name: 'shopping',
                builder: (context, state) => const ShoppingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                name: 'history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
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
        // B3 secondary surfaces: Create / Join pushed from the overview
        // action row (and the quick-switch sheet), Details under a Space,
        // with Invite + Membership nested under it.
        routes: [
          GoRoute(
            path: 'create',
            name: 'spaces-create',
            builder: (context, state) => const CreateSpaceScreen(),
          ),
          GoRoute(
            path: 'join',
            name: 'spaces-join',
            builder: (context, state) => const JoinSpaceScreen(),
          ),
          GoRoute(
            path: 'details/:spaceId',
            name: 'space-details',
            builder: (context, state) =>
                SpaceDetailsScreen(spaceId: state.pathParameters['spaceId']!),
            routes: [
              GoRoute(
                path: 'edit',
                name: 'space-edit',
                builder: (context, state) =>
                    EditSpaceScreen(spaceId: state.pathParameters['spaceId']!),
              ),
              GoRoute(
                path: 'invite',
                name: 'space-invite',
                builder: (context, state) => InviteMembersScreen(
                  spaceId: state.pathParameters['spaceId']!,
                ),
              ),
              GoRoute(
                path: 'membership',
                name: 'space-membership',
                builder: (context, state) =>
                    MembershipScreen(spaceId: state.pathParameters['spaceId']!),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/activity',
        name: 'activity',
        builder: (context, state) => const ActivityScreen(),
      ),
      // B7 notification prefs (J-12) — extracted from Activity, pushed over
      // the shell like the other secondary surfaces.
      GoRoute(
        path: '/notifications',
        name: 'notification-prefs',
        builder: (context, state) => const NotificationPrefsScreen(),
      ),
      // B8 Settings family (J-10…12 / J-20): gear → /settings; profile,
      // profile edit and language/appearance nested under it.
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'profile',
            name: 'settings-profile',
            builder: (context, state) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'edit',
                name: 'settings-profile-edit',
                builder: (context, state) => const EditProfileScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'language',
            name: 'settings-language',
            builder: (context, state) => const LanguageAppearanceScreen(),
          ),
        ],
      ),
      // B6 detail surfaces — pushed *over* the shell (no dock), like the
      // branch pages above: Purchase Record Details (immutable, J-19) and
      // Item Price History (J-18, itemId optional → empty state).
      GoRoute(
        path: '/history/record/:historyId',
        name: 'history-record',
        builder: (context, state) =>
            RecordDetailsScreen(historyId: state.pathParameters['historyId']!),
      ),
      // Two routes instead of `/history/price/:itemId?`: go_router 18.1.4
      // leaves the match list empty for the optional-param form (verified
      // by test), the literal route + param route is unambiguous.
      GoRoute(
        path: '/history/price',
        name: 'history-price',
        builder: (context, state) => const PriceHistoryScreen(),
      ),
      GoRoute(
        path: '/history/price/:itemId',
        name: 'history-price-item',
        builder: (context, state) =>
            PriceHistoryScreen(itemId: state.pathParameters['itemId']),
      ),
      // B4 inventory sub-surfaces — pushed *over* the shell (no dock), the
      // same pattern as the B6 detail routes above: Add Item, Categories,
      // and Item Details with Edit nested under it (J-5 / J-6 / J-15).
      GoRoute(
        path: '/inventory/add',
        name: 'inventory-add',
        builder: (context, state) => const AddItemScreen(),
      ),
      GoRoute(
        path: '/inventory/categories',
        name: 'inventory-categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/inventory/item/:itemId',
        name: 'inventory-item',
        builder: (context, state) =>
            ItemDetailsScreen(itemId: state.pathParameters['itemId']!),
        routes: [
          GoRoute(
            path: 'edit',
            name: 'inventory-item-edit',
            builder: (context, state) =>
                EditItemScreen(itemId: state.pathParameters['itemId']!),
          ),
        ],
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
