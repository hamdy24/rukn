import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'button.dart';

/// Emphasis of a confirmation dialog: picks the confirm pill variant and
/// the dialog's border color in one move.
enum ConfirmTone { primary, destructive }

/// App-wide dialog service (PR #1 review): the single way the app opens
/// an alert dialog. Surface, radius, border and the stacked 48px pill
/// actions live here once, callers only pass content.
class AppDialog {
  AppDialog._();

  /// Confirmation dialog: [confirmLabel] on top, [cancelLabel] under it.
  /// Returns true only when the confirm pill is tapped, false on cancel,
  /// scrim tap or back.
  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String body,
    required String confirmLabel,
    required String cancelLabel,
    ConfirmTone tone = ConfirmTone.primary,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        tone: tone,
      ),
    );
    return confirmed ?? false;
  }

  /// One-field prompt (add / rename style): returns the raw field text,
  /// or null when cancelled.
  static Future<String?> prompt({
    required BuildContext context,
    required String title,
    required String fieldLabel,
    required String confirmLabel,
    required String cancelLabel,
    String initial = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _PromptDialog(
        title: title,
        fieldLabel: fieldLabel,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        initial: initial,
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.tone,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;
  final ConfirmTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final destructive = tone == ConfirmTone.destructive;
    return AlertDialog(
      backgroundColor: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        side: BorderSide(
          color: destructive ? scheme.error : scheme.outlineVariant,
          width: 1.5,
        ),
      ),
      title: Text(title, style: theme.textTheme.titleLarge),
      content: Text(
        body,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppTheme.gutterLg,
        0,
        AppTheme.gutterLg,
        AppTheme.gutterLg,
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.gutterSm,
          children: [
            SizedBox(
              height: 48,
              child: PillButton(
                confirmLabel,
                variant: destructive
                    ? PillButtonVariant.destructive
                    : PillButtonVariant.primary,
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
            SizedBox(
              height: 48,
              child: PillButton(
                cancelLabel,
                variant: PillButtonVariant.tertiary,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.initial,
  });

  final String title;
  final String fieldLabel;
  final String confirmLabel;
  final String cancelLabel;
  final String initial;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      backgroundColor: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      title: Text(widget.title, style: theme.textTheme.titleLarge),
      content: TextField(
        controller: _controller,
        autofocus: true,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(labelText: widget.fieldLabel),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppTheme.gutterLg,
        0,
        AppTheme.gutterLg,
        AppTheme.gutterLg,
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.gutterSm,
          children: [
            SizedBox(
              height: 48,
              child: PillButton(
                widget.confirmLabel,
                onPressed: _submit,
              ),
            ),
            SizedBox(
              height: 48,
              child: PillButton(
                widget.cancelLabel,
                variant: PillButtonVariant.tertiary,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
