import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/locale_provider.dart';
import 'core/offline/offline_replay.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'features/auth/auth_providers.dart';
import 'features/walkthrough/walkthrough_providers.dart';
import 'l10n/generated/app_localizations.dart';

class RuknApp extends ConsumerWidget {
  const RuknApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).value;
    final seen = ref.watch(walkthroughSeenProvider);
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    // Theme families follow the locale MaterialApp will resolve to (the user's
    // pick, else the platform locale) — Arabic gets Cairo in every text role.
    final effectiveLocale =
        locale ?? WidgetsBinding.instance.platformDispatcher.locale;

    // Offline replay (NFR-01): run queued mutations whenever a session is
    // present — app start (initialSession), sign-in, and token refresh.
    ref.listen(authStateChangesProvider, (_, next) {
      if (next.value?.session != null) {
        ref.read(offlineReplayProvider).replay();
      }
    });

    // First frame(s): the seen-flag decides between walkthrough and app —
    // hold a branded splash so neither flashes before the flag lands.
    if (!seen.hasValue) {
      final brightness = MediaQuery.platformBrightnessOf(context);
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppTheme.background(brightness),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ركن',
                  style: TextStyle(
                    // The brand word is always Arabic — Cairo in both modes.
                    fontFamily: AppTheme.arabic,
                    fontSize: 84,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface(brightness),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 120,
                  height: 1,
                  color: AppTheme.outlineVariant(brightness),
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
      theme: AppTheme.light(effectiveLocale),
      darkTheme: AppTheme.dark(effectiveLocale),
      themeMode: themeMode,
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
