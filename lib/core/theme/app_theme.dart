import 'package:flutter/material.dart';

import '../l10n/locale_codes.dart';

/// Rukn visual world — the **Rukn Official Design System** (Stitch, D-010).
///
/// Identity: warm oat-milk surfaces (`#FCF9F3`) over an emerald-pine primary
/// (`#1A6B51`), terracotta-accent moments, pill ergonomics, tonal surface
/// hierarchy, and bilingual type:
///
/// * **Outfit** — display/headline voice
/// * **DM Sans** — title/body/label voice
/// * **DM Mono** — prices, quantities, dates (tabular figures, both locales)
/// * **Cairo** — first-class Arabic RTL family (every text role in AR)
///
/// Token values are byte-verified from the per-screen Tailwind config
/// (md5 `295F81E9F080364793355B1673D84564`, identical across Batches 1–8) and
/// the Official DS manifest. All four faces are OFL, in `assets/fonts/`.
///
/// The 10 design type roles map onto the Material TextTheme by name:
///
/// | Design role       | Material slot  | Face     | Size/line | Weight | Track |
/// |-------------------|----------------|----------|-----------|--------|-------|
/// | display-lg        | displayLarge   | Outfit   | 34/40     | 600    | -0.4  |
/// | display-lg-mobile | displayMedium  | Outfit   | 28/34     | 600    | -0.3  |
/// | display-lg-mobile | displaySmall   | Outfit   | 28/34     | 600    | -0.3  |
/// | headline-lg       | headlineLarge  | Outfit   | 22/28     | 600    | -0.2  |
/// | headline-md       | headlineMedium | Outfit   | 18/24     | 600    | -0.1  |
/// | headline-md       | headlineSmall  | Outfit   | 18/24     | 600    | -0.1  |
/// | title-md          | titleLarge     | DM Sans  | 16/22     | 600    | 0     |
/// | title-md          | titleMedium    | DM Sans  | 16/22     | 600    | 0     |
/// | mono-md           | titleSmall     | DM Mono  | 14/20     | 500    | 0     |
/// | body-md           | bodyLarge      | DM Sans  | 14/20     | 400    | 0     |
/// | body-md           | bodyMedium     | DM Sans  | 14/20     | 400    | 0     |
/// | body-sm           | bodySmall      | DM Sans  | 12/16     | 500    | 0     |
/// | label-lg          | labelLarge     | DM Sans  | 14/20     | 600    | 0     |
/// | label-sm          | labelMedium    | DM Sans  | 12/16     | 600    | +0.1  |
/// | label-sm          | labelSmall     | DM Sans  | 12/16     | 600    | +0.1  |
///
/// Material has no mono slot, so `mono-md` lives in `titleSmall` (identical
/// metrics) — read it through [monoMdOf] at call sites. Design screens also
/// cross families freely (`font-headline text-title-md`); do that with
/// `theme.textTheme.titleMedium?.copyWith(fontFamily: AppTheme.displayOf(context))`.
abstract final class AppTheme {
  // ---- Faces ----
  static const String display = 'Outfit';
  static const String ui = 'DM Sans';
  static const String mono = 'DM Mono';
  static const String arabic = 'Cairo';

  /// Display/headline face for [context]'s locale (Cairo for Arabic).
  static String displayOf(BuildContext context) =>
      Localizations.localeOf(context).languageCode == kLocaleAr ? arabic : display;

  /// The `mono-md` type role (Material has no mono slot; titleSmall matches).
  static TextStyle? monoMdOf(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall;

  /// `tabular-nums` (designMd): fixed-width digits for money, quantities,
  /// dates and chart scales — apply to any style rendering figures.
  static TextStyle tabular(TextStyle? style) =>
      (style ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // ---- Radius tokens (rounded-sm / DEFAULT / rounded-md / rounded-lg / full)
  static const double radiusSm = 8;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const double radiusFull = 9999;

  // ---- Spacing tokens ----
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 24;
  static const double pageMargin = 16;
  static const double section = 20;

  // ---- Motion (D-010): cushioned, decelerated, never bouncy ----
  static const Duration stateChange = Duration(milliseconds: 160);
  static const Duration surfaceEnter = Duration(milliseconds: 260);
  static const Cubic easeStandard = Cubic(0.22, 1, 0.36, 1);

  // ---- Elevation: Tailwind default shadows (designMd: shadow-sm on cards,
  // shadow-md on floating nav + confirmation bars; the Tailwind config has
  // no custom boxShadow, so the stock values apply) ----
  static const List<BoxShadow> shadowSm = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 3),
  ];
  static const List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -2,
    ),
  ];

  // ---- Accent (both modes) ----
  static const Color accent = Color(0xFFC8703C);

  // ---- Stock semantics (FR-INV status marks) ----
  // Light-only constants, kept until Stage 3 call sites migrate to the
  // brightness-aware accessors below (both resolve to the same light values).
  static const Color inStock = Color(0xFF1F6E4A); // light-success
  static const Color lowStock = Color(0xFF945408); // light-warning
  static const Color outStock = Color(0xFFBA1A1A); // light-error

  /// Brightness-aware stock semantics (Stage 2) — prefer these at call sites.
  static Color inStockOf(BuildContext context) =>
      RuknSemanticColors.of(context).success;
  static Color lowStockOf(BuildContext context) =>
      RuknSemanticColors.of(context).warning;
  static Color outStockOf(BuildContext context) =>
      Theme.of(context).colorScheme.error;

  // ---- Raw color tokens: (light, dark) straight from the Tailwind config ----
  static const _t = (
    primary: (light: Color(0xFF1A6B51), dark: Color(0xFF8AD6B6)),
    onPrimary: (light: Color(0xFFFFFFFF), dark: Color(0xFF003828)),
    primaryContainer: (light: Color(0xFFA6F2D1), dark: Color(0xFF1F6E54)),
    onPrimaryContainer: (light: Color(0xFF002116), dark: Color(0xFFA6F2D1)),
    secondary: (light: Color(0xFF994615), dark: Color(0xFFFFB693)),
    onSecondary: (light: Color(0xFFFFFFFF), dark: Color(0xFF562000)),
    secondaryContainer: (light: Color(0xFFFFDBCB), dark: Color(0xFF813401)),
    onSecondaryContainer: (light: Color(0xFF341000), dark: Color(0xFFFFDBCB)),
    tertiary: (light: Color(0xFF773632), dark: Color(0xFFFFB3AD)),
    onTertiary: (light: Color(0xFFFFFFFF), dark: Color(0xFF571D1B)),
    error: (light: Color(0xFFBA1A1A), dark: Color(0xFFFFB4AB)),
    onError: (light: Color(0xFFFFFFFF), dark: Color(0xFF690005)),
    errorContainer: (light: Color(0xFFFFDAD6), dark: Color(0xFF93000A)),
    onErrorContainer: (light: Color(0xFF410002), dark: Color(0xFFFFDAD6)),
    success: (light: Color(0xFF1F6E4A), dark: Color(0xFF498A6C)),
    warning: (light: Color(0xFF945408), dark: Color(0xFFA77334)),
    info: (light: Color(0xFF2A5C6B), dark: Color(0xFF5D838F)),
    background: (light: Color(0xFFFCF9F3), dark: Color(0xFF131410)),
    onBackground: (light: Color(0xFF1C1C18), dark: Color(0xFFE5E2DC)),
    surface: (light: Color(0xFFFCF9F3), dark: Color(0xFF131410)),
    surfaceContainerLowest: (light: Color(0xFFFFFFFF), dark: Color(0xFF0E0E0B)),
    surfaceContainerLow: (light: Color(0xFFF6F3ED), dark: Color(0xFF1C1C18)),
    surfaceContainer: (light: Color(0xFFF0EEE8), dark: Color(0xFF20201C)),
    surfaceContainerHigh: (light: Color(0xFFEBE8E2), dark: Color(0xFF2A2A26)),
    onSurface: (light: Color(0xFF1C1C18), dark: Color(0xFFE5E2DC)),
    onSurfaceVariant: (light: Color(0xFF3F4944), dark: Color(0xFFBEC9C2)),
    outline: (light: Color(0xFF6D7571), dark: Color(0xFF89938D)),
    outlineVariant: (light: Color(0xFFBEC9C2), dark: Color(0xFF3F4944)),
  );

  static Color _v(({Color light, Color dark}) pair, Brightness b) =>
      b == Brightness.dark ? pair.dark : pair.light;

  /// Main page background (oat in light, warm charcoal in dark).
  static Color background(Brightness b) => _v(_t.background, b);

  /// Primary text on [background] / [surface].
  static Color onSurface(Brightness b) => _v(_t.onSurface, b);

  /// Strong hairline / icon-outline color.
  static Color outline(Brightness b) => _v(_t.outline, b);

  /// 1px hairline color (designs use this inside grouped lists).
  static Color outlineVariant(Brightness b) => _v(_t.outlineVariant, b);

  static ThemeData light([Locale? locale]) => _build(Brightness.light, locale);
  static ThemeData dark([Locale? locale]) => _build(Brightness.dark, locale);

  static ColorScheme _scheme(Brightness b) {
    Color v(({Color light, Color dark}) pair) => _v(pair, b);
    return ColorScheme.fromSeed(seedColor: v(_t.primary), brightness: b).copyWith(
      primary: v(_t.primary),
      onPrimary: v(_t.onPrimary),
      primaryContainer: v(_t.primaryContainer),
      onPrimaryContainer: v(_t.onPrimaryContainer),
      secondary: v(_t.secondary),
      onSecondary: v(_t.onSecondary),
      secondaryContainer: v(_t.secondaryContainer),
      onSecondaryContainer: v(_t.onSecondaryContainer),
      tertiary: v(_t.tertiary),
      onTertiary: v(_t.onTertiary),
      error: v(_t.error),
      onError: v(_t.onError),
      errorContainer: v(_t.errorContainer),
      onErrorContainer: v(_t.onErrorContainer),
      surface: v(_t.surface),
      onSurface: v(_t.onSurface),
      // background/onBackground are deprecated (v3.18) and fall back to
      // surface/onSurface — which carry these exact design tokens.
      surfaceContainerLowest: v(_t.surfaceContainerLowest),
      surfaceContainerLow: v(_t.surfaceContainerLow),
      surfaceContainer: v(_t.surfaceContainer),
      surfaceContainerHigh: v(_t.surfaceContainerHigh),
      // The system defines no -highest level; the highest defined level
      // repeats so tonal elevation stays in the design's neutral ramp.
      surfaceContainerHighest: v(_t.surfaceContainerHigh),
      onSurfaceVariant: v(_t.onSurfaceVariant),
      outline: v(_t.outline),
      outlineVariant: v(_t.outlineVariant),
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData _build(Brightness b, Locale? locale) {
    final isAr = locale?.languageCode == kLocaleAr;
    final scheme = _scheme(b);
    // Locale-aware faces: Arabic gets Cairo everywhere except mono (numbers).
    final fDisplay = isAr ? arabic : display;
    final fUi = isAr ? arabic : ui;

    TextStyle role(
      String family,
      double size,
      double line,
      FontWeight weight,
      double track,
      Color color,
    ) =>
        TextStyle(
          fontFamily: family,
          fontSize: size,
          height: line / size,
          fontWeight: weight,
          letterSpacing: track,
          color: color,
        );

    final textTheme = TextTheme(
      displayLarge: role(fDisplay, 34, 40, FontWeight.w600, -0.4, scheme.onSurface),
      displayMedium: role(fDisplay, 28, 34, FontWeight.w600, -0.3, scheme.onSurface),
      displaySmall: role(fDisplay, 28, 34, FontWeight.w600, -0.3, scheme.onSurface),
      headlineLarge: role(fDisplay, 22, 28, FontWeight.w600, -0.2, scheme.onSurface),
      headlineMedium: role(fDisplay, 18, 24, FontWeight.w600, -0.1, scheme.onSurface),
      headlineSmall: role(fDisplay, 18, 24, FontWeight.w600, -0.1, scheme.onSurface),
      titleLarge: role(fUi, 16, 22, FontWeight.w600, 0, scheme.onSurface),
      titleMedium: role(fUi, 16, 22, FontWeight.w600, 0, scheme.onSurface),
      titleSmall: role(mono, 14, 20, FontWeight.w500, 0, scheme.onSurface),
      bodyLarge: role(fUi, 14, 20, FontWeight.w400, 0, scheme.onSurface),
      bodyMedium: role(fUi, 14, 20, FontWeight.w400, 0, scheme.onSurface),
      bodySmall: role(fUi, 12, 16, FontWeight.w500, 0, scheme.onSurfaceVariant),
      labelLarge: role(fUi, 14, 20, FontWeight.w600, 0, scheme.onSurface),
      labelMedium: role(fUi, 12, 16, FontWeight.w600, 0.1, scheme.onSurfaceVariant),
      labelSmall: role(fUi, 12, 16, FontWeight.w600, 0.1, scheme.onSurfaceVariant),
    );

    final semantic = RuknSemanticColors(
      success: _v(_t.success, b),
      warning: _v(_t.warning, b),
      info: _v(_t.info, b),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: [semantic],
      splashFactory: InkSparkle.splashFactory,
      // App bar: flat surface, sentence-case title in the title voice.
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      ),
      // Hairlines are 1px outline-variant in the design system.
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
        indent: 0,
        endIndent: 0,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.section),
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        iconColor: scheme.onSurfaceVariant,
        minTileHeight: 56,
      ),
      // Pill buttons, 44px minimum touch target, label-lg text (sticker sheet).
      // shrinkWrap: Material's padded tap-target would inflate 44px to 48px.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 1,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          textStyle: textTheme.labelLarge,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          foregroundColor: scheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          textStyle: textTheme.labelLarge,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      // Filter chips: pill, 36px min height, label-sm text.
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.primaryContainer,
        side: BorderSide.none,
        labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        showCheckmark: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
      // Bridge for the floating pill nav dock (exact dock lands in Stage 3).
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primary,
        elevation: 1,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
            size: 22,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => (states.contains(WidgetState.selected)
                  ? textTheme.labelMedium?.copyWith(color: scheme.onPrimary)
                  : textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant))!,
        ),
      ),
      // Sheet/dialog panel: surface-container-low, 24px radius, 1px
      // outline-variant hairline, drag handle (sticker sheet).
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        titleTextStyle: role(fDisplay, 16, 22, FontWeight.w600, 0, scheme.onSurface),
        contentTextStyle: role(fUi, 12, 16, FontWeight.w500, 0, scheme.onSurfaceVariant),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        dragHandleSize: const Size(32, 4),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(radiusLg)),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      // Toast: pill, primary background, body-sm text, undo in primary-container.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.primary,
        contentTextStyle: role(fUi, 12, 16, FontWeight.w500, 0, scheme.onPrimary),
        actionTextColor: scheme.primaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        elevation: 0,
      ),
      // Inputs: 16px boxed, 48px min height, outline-variant hairline,
      // primary focus, 2px error ring (sticker sheet).
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: scheme.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        labelStyle: role(fUi, 12, 16, FontWeight.w600, 0.1, scheme.onSurfaceVariant),
        floatingLabelStyle: role(fUi, 12, 16, FontWeight.w600, 0.1, scheme.primary),
        hintStyle: role(fUi, 14, 20, FontWeight.w400, 0, scheme.onSurfaceVariant),
        errorStyle: role(fUi, 12, 16, FontWeight.w500, 0, scheme.error),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

/// Semantic colors the design system adds beyond Material's scheme
/// (`success` / `warning` / `info`). Read via [RuknSemanticColors.of].
class RuknSemanticColors extends ThemeExtension<RuknSemanticColors> {
  const RuknSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color success;
  final Color warning;
  final Color info;

  static RuknSemanticColors of(BuildContext context) =>
      Theme.of(context).extension<RuknSemanticColors>()!;

  @override
  RuknSemanticColors copyWith({Color? success, Color? warning, Color? info}) =>
      RuknSemanticColors(
        success: success ?? this.success,
        warning: warning ?? this.warning,
        info: info ?? this.info,
      );

  @override
  RuknSemanticColors lerp(RuknSemanticColors? other, double t) {
    if (other == null) return this;
    return RuknSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
