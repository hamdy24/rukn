import 'package:flutter/material.dart';

/// Rukn visual world — "khatt & the mistara ruled board".
///
/// Identity: a household ledger written on the calligrapher's ruled board.
/// Structure comes from parallel hairline rules (mistara), headings are
/// rubricated (carmine), state marks read like stamps, and gold hairlines
/// are reserved for owner/star moments. Material 3 governs structure and
/// components; the world shows through color roles, type, shape and motion.
///
/// Faces: Amiri (Bulaq-press naskh — display/headings, both scripts) over
/// Readex Pro (bilingual UI — body/labels, both scripts). Both OFL, in
/// assets/fonts/. Iron-gall ink is blue-black, never pure black.
abstract final class AppTheme {
  // ---- Palette: light (stone paper) ----
  static const Color paper = Color(0xFFF4F3F0); // cool stone, not cream
  static const Color paperRaised = Color(0xFFECEAE4);
  static const Color ink = Color(0xFF20232B); // iron-gall blue-black
  static const Color inkSoft = Color(0xFF565A66); // secondary text on paper
  static const Color rule = Color(0xFFCFCCC4); // mistara hairline
  static const Color rubric = Color(0xFFA32B33); // committed accent
  static const Color gold = Color(0xFFA97C2F); // owner/star, sparingly

  // ---- Palette: dark (ink ground) ----
  static const Color inkGround = Color(0xFF17181C);
  static const Color inkGroundRaised = Color(0xFF212228);
  static const Color paperText = Color(0xFFE8E6E0);
  static const Color paperTextSoft = Color(0xFFA3A5AF);
  static const Color ruleDark = Color(0xFF3A3B42);
  static const Color rubricDark = Color(0xFFD98A90); // lifted for contrast

  // ---- Stock semantics (FR-INV status stamps) ----
  static const Color inStock = Color(0xFF2E6B4F);
  static const Color lowStock = Color(0xFF8A6100);
  static const Color outStock = rubric; // needed = rubric red

  static Color currentRubric(Brightness b) => b == Brightness.dark ? rubricDark : rubric;
  static Color currentRule(Brightness b) => b == Brightness.dark ? ruleDark : rule;

  static const String display = 'Amiri';
  static const String ui = 'ReadexPro';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final accent = isDark ? rubricDark : rubric;
    final base = ColorScheme.fromSeed(
      seedColor: isDark ? rubricDark : rubric,
      brightness: brightness,
    );
    final scheme = base.copyWith(
      primary: accent,
      onPrimary: isDark ? const Color(0xFF2A1416) : Colors.white,
      primaryContainer: isDark ? const Color(0xFF4A2C30) : const Color(0xFFF3E0E1),
      onPrimaryContainer: isDark ? const Color(0xFFF6D7D9) : const Color(0xFF6B1B21),
      surface: isDark ? inkGround : paper,
      surfaceContainer: isDark ? inkGroundRaised : paperRaised,
      surfaceContainerLow: isDark ? inkGround : paper,
      surfaceContainerHigh: isDark ? inkGroundRaised : paperRaised,
      onSurface: isDark ? paperText : ink,
      onSurfaceVariant: isDark ? paperTextSoft : inkSoft,
      outline: isDark ? ruleDark : rule,
      outlineVariant: isDark ? ruleDark : rule,
      surfaceTint: Colors.transparent,
      error: isDark ? const Color(0xFFF2B8B5) : const Color(0xFF8C1D18),
      onError: isDark ? const Color(0xFF4E0F0C) : Colors.white,
      // Stock semantics exposed as custom roles via extension below.
      secondary: isDark ? const Color(0xFF8FBFA9) : inStock,
      onSecondary: isDark ? const Color(0xFF10231A) : Colors.white,
      tertiary: isDark ? const Color(0xFFD3A75A) : lowStock,
      onTertiary: isDark ? const Color(0xFF2B1F07) : Colors.white,
    );

    final textTheme = TextTheme(
      // Display voice: Amiri, both scripts.
      displayLarge: TextStyle(fontFamily: display, fontSize: 57, height: 1.15, fontWeight: FontWeight.w700, color: scheme.onSurface),
      displayMedium: TextStyle(fontFamily: display, fontSize: 45, height: 1.15, fontWeight: FontWeight.w700, color: scheme.onSurface),
      displaySmall: TextStyle(fontFamily: display, fontSize: 36, height: 1.2, fontWeight: FontWeight.w700, color: scheme.onSurface),
      headlineLarge: TextStyle(fontFamily: display, fontSize: 32, height: 1.25, fontWeight: FontWeight.w700, color: scheme.onSurface),
      headlineMedium: TextStyle(fontFamily: display, fontSize: 28, height: 1.25, fontWeight: FontWeight.w700, color: scheme.onSurface),
      headlineSmall: TextStyle(fontFamily: display, fontSize: 24, height: 1.3, fontWeight: FontWeight.w400, color: scheme.onSurface),
      titleLarge: TextStyle(fontFamily: display, fontSize: 22, height: 1.3, fontWeight: FontWeight.w700, color: scheme.onSurface),
      titleMedium: TextStyle(fontFamily: ui, fontSize: 16, height: 1.4, fontWeight: FontWeight.w600, color: scheme.onSurface),
      titleSmall: TextStyle(fontFamily: ui, fontSize: 14, height: 1.4, fontWeight: FontWeight.w600, color: scheme.onSurface),
      // UI voice: Readex Pro, both scripts.
      bodyLarge: TextStyle(fontFamily: ui, fontSize: 16, height: 1.5, fontWeight: FontWeight.w400, color: scheme.onSurface),
      bodyMedium: TextStyle(fontFamily: ui, fontSize: 14, height: 1.5, fontWeight: FontWeight.w400, color: scheme.onSurface),
      bodySmall: TextStyle(fontFamily: ui, fontSize: 12, height: 1.45, fontWeight: FontWeight.w400, color: scheme.onSurfaceVariant),
      labelLarge: TextStyle(fontFamily: ui, fontSize: 14, height: 1.3, fontWeight: FontWeight.w600, letterSpacing: 0.2, color: scheme.onSurface),
      labelMedium: TextStyle(fontFamily: ui, fontSize: 12, height: 1.3, fontWeight: FontWeight.w600, letterSpacing: 0.2, color: scheme.onSurfaceVariant),
      labelSmall: TextStyle(fontFamily: ui, fontSize: 11, height: 1.3, fontWeight: FontWeight.w500, letterSpacing: 0.3, color: scheme.onSurfaceVariant),
    );

    final ruled = BorderSide(color: scheme.outline, width: 1);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      // App bar: paper masthead, Amiri title, no elevation (rules do hierarchy).
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      ),
      // Mistara: hairline rules instead of card boxes.
      dividerTheme: DividerThemeData(
        color: scheme.outline,
        thickness: 1,
        space: 1,
        indent: 0,
        endIndent: 0,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        iconColor: scheme.onSurfaceVariant,
        minTileHeight: 56,
      ),
      // Stamped buttons: squared, letterpress feel.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary, textStyle: textTheme.labelLarge),
      ),
      // Stamp-like status chips: squared marks, outline only.
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: scheme.outline),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        showCheckmark: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
            size: 22,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => (states.contains(WidgetState.selected)
                  ? textTheme.labelMedium
                  : textTheme.labelSmall)!
              .copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: ruled,
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainer,
        elevation: 0,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.surface),
        actionTextColor: scheme.primaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: ruled,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        labelStyle: TextStyle(fontFamily: ui, color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(fontFamily: ui, color: scheme.onSurfaceVariant),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      // One authored motion world: Material defaults, Predictive Back honored.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      }),
    );
  }
}
