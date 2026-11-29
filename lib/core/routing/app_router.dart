import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';

/// Root router — grows per milestone (see extras/IMPLEMENTATION_PLAN.md).
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);
