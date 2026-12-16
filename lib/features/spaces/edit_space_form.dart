import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/routing/app_nav.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import 'space_model.dart';
import 'spaces_providers.dart';

/// B3 "Edit Space" form body (FR-SPC-02): name + code-only 3-way currency
/// grid, the saved banner, and the Cancel / Save Changes row.
///
/// Screen-specific, so it lives in its own widget file under the feature
/// directory (widget-extraction rule, PR #2 review). It owns the form
/// state and the save / currency / cancel behaviour; the screen resolves
/// the [Space] and picks between the skeleton, the not-found state and
/// this form.
///
/// Backend: `SpacesRepository.updateSpace` — member-level UPDATE, RLS
/// `spaces_update_member` (migration 0013). Both roles edit, matching the
/// design's non-gated Edit pill.
class EditSpaceForm extends ConsumerStatefulWidget {
  const EditSpaceForm({super.key, required this.space});

  final Space space;

  @override
  ConsumerState<EditSpaceForm> createState() => _EditSpaceFormState();
}

class _EditSpaceFormState extends ConsumerState<EditSpaceForm> {
  final _nameController = TextEditingController();
  String _currency = kSpaceCurrencies.first;
  String? _nameError;
  bool _busy = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    // The screen only builds this form once the Space has resolved, so the
    // seed values are available here (no post-frame wait needed).
    _nameController.text = widget.space.name;
    _currency = widget.space.currency;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save(AppLocalizations l10n) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = l10n.spaceNameEmpty;
        _saved = false;
      });
      return;
    }
    setState(() {
      _nameError = null;
      _busy = true;
    });
    try {
      await ref
          .read(spacesRepositoryProvider)
          .updateSpace(
            spaceId: widget.space.id,
            name: name,
            currency: _currency,
          );
      ref.invalidate(spacesProvider);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _saved = true;
      });
    } catch (_) {
      // Present a clean message, not the raw exception (the app-wide error
      // handler lands in a later review round).
      if (!mounted) return;
      setState(() => _busy = false);
      AppToast.show(context, l10n.actionFailed, tone: ToastTone.error);
    }
  }

  Future<void> _onCurrencyTap(String code, AppLocalizations l10n) async {
    if (_busy || code == _currency) return;
    final confirmed = await _confirmCurrency(code);
    if (confirmed != true || !mounted) return;
    setState(() {
      _currency = code;
      _saved = false;
    });
    await _save(l10n);
  }

  /// B3 currency-change confirmation: history keeps its recorded currency,
  /// new checkouts use the new one — gated before anything is written.
  /// Bespoke by design (warning border, exchange icon, bold before/after
  /// codes), so it goes through [AppDialog.custom] with its own content
  /// widget instead of a built-in shape.
  Future<bool?> _confirmCurrency(String target) {
    return AppDialog.custom<bool>(
      context: context,
      child: _CurrencyChangeDialog(current: _currency, target: target),
    );
  }

  void _goBack() => AppNav.goBack(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.gutterMd,
          children: [
            if (_saved)
              Container(
                padding: const EdgeInsets.all(AppTheme.gutterMd),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    Expanded(
                      child: Text(
                        l10n.editSpaceSaved,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            LedgerCard(
              spacing: AppTheme.gutterMd,
              children: [
                InputField(
                  label: l10n.spaceNameLabel,
                  controller: _nameController,
                  errorText: _nameError,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_nameError != null || _saved) {
                      setState(() {
                        _nameError = null;
                        _saved = false;
                      });
                    }
                  },
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6, // gap-1.5
                  children: [
                    Text(
                      l10n.currencyLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < kSpaceCurrencies.length; i++) ...[
                          if (i > 0) const SizedBox(width: AppTheme.gutterSm),
                          Expanded(
                            child: _CurrencyCodeCell(
                              code: kSpaceCurrencies[i],
                              selected: _currency == kSpaceCurrencies[i],
                              onTap: () =>
                                  _onCurrencyTap(kSpaceCurrencies[i], l10n),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      l10n.currencyChangeNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.gutterXs),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: PillButton(
                          l10n.cancel,
                          variant: PillButtonVariant.tertiary,
                          onPressed: _busy ? null : _goBack,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: PillButton(
                          l10n.saveChanges,
                          onPressed: _busy ? null : () => _save(l10n),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// B3 edit currency cell: code only (no name sub-label — that's the
/// Create variant), selected = solid primary, rest = quiet outlined.
class _CurrencyCodeCell extends StatelessWidget {
  const _CurrencyCodeCell({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusMd);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? scheme.primary : scheme.surfaceContainerLow,
        borderRadius: radius,
        border: selected ? null : Border.all(color: scheme.outlineVariant),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.gutterMd,
                  vertical: AppTheme.gutterSm,
                ),
                child: Text(
                  code,
                  style: AppTheme.monoMdOf(context)?.copyWith(
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bespoke currency-change confirmation content, presented through
/// [AppDialog.custom]. The warning border, exchange icon and bold
/// before/after codes are real content customization, so it isn't folded
/// into the built-in confirm shape.
class _CurrencyChangeDialog extends StatelessWidget {
  const _CurrencyChangeDialog({required this.current, required this.target});

  final String current;
  final String target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strong = theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
    );
    return AlertDialog(
      backgroundColor: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        side: BorderSide(color: scheme.secondary, width: 2),
      ),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.currency_exchange, size: 22, color: scheme.secondary),
          const SizedBox(width: AppTheme.gutterSm),
          Expanded(
            child: Text(
              l10n.currencyChangeDialogTitle(target),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
      content: Text.rich(
        TextSpan(
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          children: [
            TextSpan(text: l10n.currencyDlgBefore),
            TextSpan(text: current, style: strong),
            TextSpan(text: l10n.currencyDlgMiddle),
            TextSpan(text: target, style: strong),
            TextSpan(text: l10n.currencyDlgAfter),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppTheme.gutterLg,
        0,
        AppTheme.gutterLg,
        AppTheme.gutterLg,
      ),
      actions: [
        PillButton(
          l10n.cancel,
          variant: PillButtonVariant.tertiary,
          onPressed: () => Navigator.pop(context, false),
        ),
        PillButton(
          l10n.currencyChangeConfirm,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
