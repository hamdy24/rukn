import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/locale_provider.dart';
import 'core/offline/offline_replay.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_providers.dart';
import 'features/walkthrough/walkthrough_providers.dart';
import 'l10n/generated/app_localizations.dart';

class RuknApp extends ConsumerWidget {
  const RuknApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).value;
    final seen = ref.watch(walkthroughSeenProvider);

    // Offline replay (NFR-01): run queued mutations whenever a session is
    // present — app start (initialSession), sign-in, and token refresh.
    ref.listen(authStateChangesProvider, (_, next) {
      if (next.value?.session != null) replayWithSupabase();
    });

    // First frame(s): the seen-flag decides between walkthrough and app —
    // hold a branded paper splash so neither flashes before the flag lands.
    if (!seen.hasValue) {
      final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          backgroundColor: dark ? AppTheme.inkGround : AppTheme.paper,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ركن',
                  style: TextStyle(
                    fontFamily: AppTheme.display,
                    fontSize: 84,
                    fontWeight: FontWeight.w700,
                    color: dark ? AppTheme.paperText : AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 120,
                  height: 1,
                  color: dark ? AppTheme.ruleDark : AppTheme.rule,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'Rukn',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
