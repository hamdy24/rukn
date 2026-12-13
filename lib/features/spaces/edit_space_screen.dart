import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import 'space_model.dart';
import 'spaces_providers.dart';
import 'spaces_screen.dart';

/// B3 "Edit Space" (FR-SPC-02): name + code-only 3-way currency grid in
/// the form card, the currency-change confirmation dialog (history is
/// never rewritten), the "Space details updated." saved banner, and the
/// Cancel / Save Changes row.
///
/// Flow (the prototype's preview states are contradictory as a strict
/// flow, so this reads them as): tapping a *different* currency opens the
/// confirmation (the currency buttons' wiring); Confirm applies it and
/// saves; Save Changes validates + saves; Cancel pops back to Details.
///
/// Backend: `SpacesRepository.updateSpace` — member-level UPDATE, RLS
/// `spaces_update_member` (migration 0013). Both roles edit, matching the
/// design's non-gated Edit pill.
class EditSpaceScreen extends ConsumerStatefulWidget {
  const EditSpaceScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<EditSpaceScreen> createState() => _EditSpaceScreenState();
}

class _EditSpaceScreenState extends ConsumerState<EditSpaceScreen> {
  final _nameController = TextEditingController();
  String _currency = kSpaceCurrencies.first;
  String? _nameError;
  bool _busy = false;
  bool _saved = false;
  bool _seeded = false;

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
            spaceId: widget.spaceId,
            name: name,
            currency: _currency,
          );
      ref.invalidate(spacesProvider);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _saved = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      AppToast.show(context, '$e', tone: ToastTone.error);
    }
  }

  Future<void> _onCurrencyTap(String code, AppLocalizations l10n) async {
    if (_busy || code == _currency) return;
    final confirmed = await _confirmCurrency(l10n, code);
    if (confirmed != true || !mounted) return;
    setState(() {
      _currency = code;
      _saved = false;
    });
    await _save(l10n);
  }

  /// B3 currency-change confirmation: history keeps its recorded currency,
  /// new checkouts use the new one — gated before anything is written.
  /// Bespoke by design: the warning border, the currency-exchange icon and
  /// the bold before/after codes inside a rich-text body are real content
  /// customization, so this one calls showDialog instead of AppDialog.
  Future<bool?> _confirmCurrency(AppLocalizations l10n, String target) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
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
                TextSpan(text: _currency, style: strong),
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
              onPressed: () => Navigator.pop(dialogContext, false),
            ),
            PillButton(
              l10n.currencyChangeConfirm,
              onPressed: () => Navigator.pop(dialogContext, true),
            ),
          ],
        );
      },
    );
  }

  void _popBack() {
    context.canPop() ? context.pop() : context.go(AppRoutes.spaces);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.value ?? const <Space>[];
    Space? space;
    for (final s in spaces) {
      if (s.id == widget.spaceId) {
        space = s;
        break;
      }
    }
    final resolved = space;

    // Seed the form once, after the async space resolves (the controller
    // cannot be filled in initState — the value isn't there yet).
    if (resolved != null && !_seeded) {
      _seeded = true;
      final seeded = resolved;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _nameController.text = seeded.name;
        setState(() => _currency = seeded.currency);
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            spacesCenteredHeader(context, l10n.editSpace),
            Expanded(
              child: spacesAsync.hasValue && resolved == null
                  ? EmptyLedger(
                      art: const CornerArt(),
                      title: l10n.spaceNotFoundTitle,
                      body: l10n.spaceNotFoundBody,
                      action: PillButton(
                        l10n.navHome,
                        variant: PillButtonVariant.tertiary,
                        onPressed: () => context.go(AppRoutes.home),
                      ),
                    )
                  : resolved == null
                  ? const Center(child: _EditSkeleton())
                  : _form(l10n, theme, theme.colorScheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l10n, ThemeData theme, ColorScheme scheme) {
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
                          onPressed: _busy ? null : _popBack,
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

/// Loading state: one static skeleton card (never a spinner — see
/// [SpacesScreen]'s skeleton rule).
class _EditSkeleton extends StatelessWidget {
  const _EditSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.gutterLg),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.shadowSm,
          ),
          child: FractionallySizedBox(
            widthFactor: 0.7,
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
