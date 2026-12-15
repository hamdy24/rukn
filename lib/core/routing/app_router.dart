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
import 'app_routes.dart';

/// Root router — ledger shell (M0–M7 history in extras/IMPLEMENTATION_PLAN.md).
///
/// Every `path:` reads from [AppRoutes] (magic-string rule): the routes
/// class is the single source for both declarations and navigation, and
/// nested Spaces/History children are declared flat with their full path
/// so no path literal lives outside it.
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
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final location = state.matchedLocation;

      final seen = ref.read(walkthroughSeenProvider).value ?? false;
      if (!seen && location != AppRoutes.welcome) return AppRoutes.welcome;
      // intro exempt from auth guard
      if (location == AppRoutes.welcome) return null;

      if (!AppConfig.hasSupabaseConfig) return null;
      final signedIn = ref.read(currentUserProvider) != null;
      if (!signedIn && location != AppRoutes.auth) return AppRoutes.auth;
      if (signedIn && location == AppRoutes.auth) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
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
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inventory,
                name: 'inventory',
                builder: (context, state) => const InventoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shopping,
                name: 'shopping',
                builder: (context, state) => const ShoppingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                name: 'history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.auth,
        name: 'auth',
        builder: (context, state) => const AuthScreen(),
      ),
      // B3 Spaces surfaces: overview, then Create / Join pushed from the
      // overview action row (and the quick-switch sheet), Details under a
      // Space, with Invite + Membership nested under it.
      GoRoute(
        path: AppRoutes.spaces,
        name: 'spaces',
        builder: (context, state) => const SpacesScreen(),
      ),
      GoRoute(
        path: AppRoutes.spacesCreate,
        name: 'spaces-create',
        builder: (context, state) => const CreateSpaceScreen(),
      ),
      GoRoute(
        path: AppRoutes.spacesJoin,
        name: 'spaces-join',
        builder: (context, state) => const JoinSpaceScreen(),
      ),
      GoRoute(
        path: AppRoutes.spaceDetailsPattern,
        name: 'space-details',
        builder: (context, state) => SpaceDetailsScreen(
          spaceId: state.pathParameters[AppRoutes.spaceIdParam]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.spaceEditPattern,
        name: 'space-edit',
        builder: (context, state) => EditSpaceScreen(
          spaceId: state.pathParameters[AppRoutes.spaceIdParam]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.spaceInvitePattern,
        name: 'space-invite',
        builder: (context, state) => InviteMembersScreen(
          spaceId: state.pathParameters[AppRoutes.spaceIdParam]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.spaceMembershipPattern,
        name: 'space-membership',
        builder: (context, state) => MembershipScreen(
          spaceId: state.pathParameters[AppRoutes.spaceIdParam]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.activity,
        name: 'activity',
        builder: (context, state) => const ActivityScreen(),
      ),
      // B7 notification prefs (J-12) — extracted from Activity, pushed over
      // the shell like the other secondary surfaces.
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notification-prefs',
        builder: (context, state) => const NotificationPrefsScreen(),
      ),
      // B8 Settings family (J-10…12 / J-20): gear → /settings; profile,
      // profile edit and language/appearance nested under it.
      GoRoute(
        path: AppRoutes.settings,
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
        path: AppRoutes.historyRecordPattern,
        name: 'history-record',
        builder: (context, state) => RecordDetailsScreen(
          historyId: state.pathParameters[AppRoutes.historyIdParam]!,
        ),
      ),
      // Two routes instead of `/history/price/:itemId?`: go_router 18.1.4
      // leaves the match list empty for the optional-param form (verified
      // by test), the literal route + param route is unambiguous.
      GoRoute(
        path: AppRoutes.historyPrice,
        name: 'history-price',
        builder: (context, state) => const PriceHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.historyPriceItemPattern,
        name: 'history-price-item',
        builder: (context, state) => PriceHistoryScreen(
          itemId: state.pathParameters[AppRoutes.itemIdParam],
        ),
      ),
      // B4 inventory sub-surfaces — pushed *over* the shell (no dock), the
      // same pattern as the B6 detail routes above: Add Item, Categories,
      // and Item Details with Edit nested under it (J-5 / J-6 / J-15).
      GoRoute(
        path: AppRoutes.inventoryAdd,
        name: 'inventory-add',
        builder: (context, state) => const AddItemScreen(),
      ),
      GoRoute(
        path: AppRoutes.inventoryCategories,
        name: 'inventory-categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.inventoryItemPattern,
        name: 'inventory-item',
        builder: (context, state) => ItemDetailsScreen(
          itemId: state.pathParameters[AppRoutes.itemIdParam]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.inventoryItemEditPattern,
        name: 'inventory-item-edit',
        builder: (context, state) => EditItemScreen(
          itemId: state.pathParameters[AppRoutes.itemIdParam]!,
        ),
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
