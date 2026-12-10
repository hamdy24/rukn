import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Labeled input from the sticker sheet (`input-field-*`): `label-sm` above,
/// 48px boxed field (radius-16, outline-variant hairline — theme defaults),
/// `body-sm` helper below. Error state: label turns error-colored,
/// [errorText] renders below in the theme's error style (2px error ring
/// comes from the theme).
///
/// [mono] switches the entered text to the `mono-md` role (money/numeric
/// fields per the sticker). Errors come from [errorText] when the call
/// site owns them, or from a [validator] run by the surrounding Form.
class InputField extends StatelessWidget {
  const InputField({
    super.key,
    required this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autofillHints,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.mono = false,
    this.textAlign = TextAlign.start,
    this.textCapitalization = TextCapitalization.none,
    this.labelTrailing,
    this.suffixIcon,
    this.autofillHints,
  });

  /// Persistent label above the field (never floats).
  final String label;

  /// Placeholder inside the field.
  final String? hint;

  /// Supporting text below the field (replaced by [errorText] on error).
  final String? helper;

  /// Explicit error: recolors the label, rings the border, shows below.
  final String? errorText;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final ValueChanged<String>? onChanged;

  /// Fires when the keyboard action completes (done / submit).
  final ValueChanged<String>? onSubmitted;

  /// Form wiring: runs with the surrounding [Form]'s validate pass, the
  /// message lands in the field's error state.
  final FormFieldValidator<String>? validator;

  /// Autofill category hints (email / password / one time code).
  final Iterable<String>? autofillHints;

  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int maxLines;

  /// Render entered text in the `mono-md` role (DM Mono / Cairo).
  final bool mono;

  /// Horizontal alignment of the entered text (B3 join code is centered).
  final TextAlign textAlign;

  /// Caps/uppercases as typed (B3 join code field).
  final TextCapitalization textCapitalization;

  /// Widget pinned to the end of the label row (B2 password label +
  /// "Forgot password?" link).
  final Widget? labelTrailing;

  /// Widget inside the field's trailing edge (B2 password visibility
  /// toggle); gets the 36×36 touch constraints.
  final Widget? suffixIcon;

  /// Autofill category hints (email/password on the auth screens).
  final List<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelTrailing == null)
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: hasError ? scheme.error : scheme.onSurfaceVariant,
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: hasError ? scheme.error : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              labelTrailing!,
            ],
          ),
        const SizedBox(height: 6), // gap-1.5
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          readOnly: readOnly,
          autofocus: autofocus,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          validator: validator,
          autofillHints: autofillHints,
          maxLines: maxLines,
          textAlign: textAlign,
          textCapitalization: textCapitalization,
          style: mono ? AppTheme.monoMdOf(context) : null,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            errorMaxLines: 2,
            suffixIcon: suffixIcon,
            suffixIconConstraints: suffixIcon == null
                ? null
                : const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ),
        if (!hasError && helper != null) ...[
          const SizedBox(height: 6), // gap-1.5
          Text(helper!, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}

/// Pill search field from the sticker sheet (`input-field-icon`):
/// radius-full, surface-container-lowest, `shadow-sm`, primary 20px search
/// icon with a 10px gap, borderless transparent input (`body-md` text).
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.hint,
    this.controller,
    this.onChanged,
    this.textInputAction,
    this.semanticsLabel,
  });

  final String? hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  /// Accessible name (the sticker's `sr-only` label).
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final field = TextFormField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        hintText: hint,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(end: 10), // gap-2.5
          child: Icon(Icons.search, size: 20, color: scheme.primary),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 20,
          minHeight: 20,
        ),
      ),
    );
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        boxShadow: AppTheme.shadowSm,
      ),
      child: field,
    );
    if (semanticsLabel == null) return box;
    return Semantics(container: true, label: semanticsLabel, child: box);
  }
}
