import 'package:flutter/material.dart';

/// Pill button variants from the Stitch component sheet (`button-*`).
enum PillButtonVariant { primary, secondary, tertiary, destructive }

/// 44px minimum pill button, `label-lg` text, pill radius (theme default).
///
/// * [primary] — solid primary + `shadow-sm` (elevation 1)
/// * [secondary] — primary-container, no shadow
/// * [tertiary] — surface-container, `px-4`
/// * [destructive] — solid error, no shadow
///
/// Disabled (null [onPressed]): surface-container-high at 60% opacity,
/// exactly like the sticker's disabled state.
class PillButton extends StatelessWidget {
  const PillButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.variant = PillButtonVariant.primary,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillButtonVariant variant;

  /// Optional leading icon (`button-with-icon`, 18px, gap-1.5).
  final IconData? icon;

  /// Busy state (B2 auth submit): 18px spinner + [label] ("Signing in…"),
  /// pressed-down at 75% opacity instead of the flat disabled look —
  /// [onPressed] is ignored while busy.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (
      Color background,
      Color foreground,
      double elevation,
      EdgeInsetsGeometry padding,
    ) = switch (variant) {
      PillButtonVariant.primary => (
        scheme.primary,
        scheme.onPrimary,
        1,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      PillButtonVariant.secondary => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        0,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      PillButtonVariant.tertiary => (
        scheme.surfaceContainer,
        scheme.onSurface,
        0,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      PillButtonVariant.destructive => (
        scheme.error,
        scheme.onError,
        0,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
    };

    // D-012 responsive rule: labels ellipsize instead of overflowing when a
    // PillButton gets a narrow slot (e.g. half a row at 320px widths).
    final Widget labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final Widget child = busy
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              ),
              const SizedBox(width: 6), // gap-1.5
              Flexible(child: labelWidget),
            ],
          )
        : icon == null
        ? labelWidget
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 6), // gap-1.5
              Flexible(child: labelWidget),
            ],
          );

    final effectiveOnPressed = busy ? null : onPressed;
    final button = FilledButton(
      onPressed: effectiveOnPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: busy
            ? background
            : scheme.surfaceContainerHigh,
        disabledForegroundColor: busy ? foreground : scheme.onSurfaceVariant,
        elevation: elevation,
        padding: padding,
      ),
      child: child,
    );
    if (effectiveOnPressed != null) return button;
    return Opacity(opacity: busy ? 0.75 : 0.6, child: button);
  }
}

/// 44×44 icon-only pill (`button-icon`): surface-container-lowest,
/// `shadow-sm`, 20px icon. [tooltip] doubles as the accessible name.
class PillIconButton extends StatelessWidget {
  const PillIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: scheme.surfaceContainerLowest,
        foregroundColor: scheme.onSurface,
        disabledBackgroundColor: scheme.surfaceContainerHigh,
        disabledForegroundColor: scheme.onSurfaceVariant,
        elevation: 1,
        padding: EdgeInsets.zero,
        minimumSize: const Size(44, 44),
      ),
      child: Icon(icon, size: 20),
    );
    final result = onPressed == null
        ? Opacity(opacity: 0.6, child: button)
        : button;
    if (tooltip == null) return result;
    return Tooltip(message: tooltip!, child: result);
  }
}
