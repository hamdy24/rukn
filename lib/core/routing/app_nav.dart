import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// The one navigation entry point (PR #2 review): every screen routes
/// through these methods instead of calling the go_router context
/// extensions directly, so a future router replacement edits only this
/// file. Pair with the AGENTS.md rule — new call sites must use AppNav,
/// existing ones migrate as they are touched.
abstract final class AppNav {
  /// Replaces the whole navigation stack with [location].
  static void go(BuildContext context, String location) => context.go(location);

  /// Pushes [location] onto the stack.
  static Future<T?> push<T>(BuildContext context, String location) =>
      context.push<T>(location);

  /// Swaps the top of the stack for [location].
  static void replace(BuildContext context, String location) =>
      context.replace(location);

  /// Pops the top of the stack.
  static void pop(BuildContext context) => context.pop();

  /// Whether there is a stack to pop.
  static bool canPop(BuildContext context) => context.canPop();

  /// Pops when there is a stack to pop, otherwise goes to [fallback].
  /// Guards back buttons on freshly pushed stacks that have nothing to pop.
  static void goBack(
    BuildContext context, {
    String fallback = AppRoutes.spaces,
  }) => context.canPop() ? context.pop() : context.go(fallback);
}
