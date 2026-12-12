import 'package:flutter/material.dart';

/// Tone of an in-app toast — picks the theme's container pair so the
/// state reads at a glance (info keeps the theme's default surface).
enum ToastTone { info, success, error }

/// App-wide toast service (PR #1 review): the single way the app surfaces
/// a SnackBar. Placement, duration and the floating behavior stay in the
/// theme's `snackBarTheme`, callers only pass the message and the tone.
class AppToast {
  AppToast._();

  static void show(
    BuildContext context,
    String message, {
    ToastTone tone = ToastTone.info,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: switch (tone) {
            ToastTone.info => null,
            ToastTone.success => TextStyle(color: scheme.onPrimaryContainer),
            ToastTone.error => TextStyle(color: scheme.onErrorContainer),
          },
        ),
        backgroundColor: switch (tone) {
          ToastTone.info => null,
          ToastTone.success => scheme.primaryContainer,
          ToastTone.error => scheme.errorContainer,
        },
      ),
    );
  }
}
