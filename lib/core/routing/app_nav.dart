import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// Navigation wrapper (PR #2 review): the single seam between screens and
/// the routing package. Screens call [AppNav.goBack] instead of spelling
/// `context.pop` / `context.go` themselves, so a future router swap only
/// edits this file (plus the router in `app_router.dart`).
///
/// Rule: new navigation goes through [AppNav]. Existing call sites are
/// migrated lazily, not all at once.
abstract final class AppNav {
  AppNav._();

  /// Pop the current route when there is one underneath, otherwise fall
  /// back to [fallback] so a back action never dead-ends the user.
  static void goBack(
    BuildContext context, {
    String fallback = AppRoutes.spaces,
  }) {
    context.canPop() ? context.pop() : context.go(fallback);
  }
}
