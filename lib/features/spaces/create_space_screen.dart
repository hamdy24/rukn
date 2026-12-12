import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import 'space_model.dart';
import 'spaces_providers.dart';
import 'spaces_screen.dart';

/// B3 "Create Space" (FR-SPC-01): hero + form card (name, 3-way currency
/// grid) with the design's validation error, then the "is ready" success
/// view whose actions open the new Space's home or invite screen.
class CreateSpaceScreen extends ConsumerStatefulWidget {
  const CreateSpaceScreen({super.key});

  @override
  ConsumerState<CreateSpaceScreen> createState() => _CreateSpaceScreenState();
}

class _CreateSpaceScreenState extends ConsumerState<CreateSpaceScreen> {
  final _nameController = TextEditingController();
  String _currency = kSpaceCurrencies.first;
  String? _nameError;
  bool _busy = false;
  Space? _created;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      setState(() => _nameError = l10n.spaceNameError);
      return;
    }
    setState(() {
      _nameError = null;
      _busy = true;
    });
    try {
      final created = await ref
          .read(spacesRepositoryProvider)
          .createSpace(name: name, currency: _currency);
      ref.invalidate(spacesProvider);
      // Design: the new Space becomes the active one.
      await ref.read(lastActiveSpaceIdProvider.notifier).select(created.id);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _created = created;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      AppToast.show(context, '$e', tone: ToastTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            spacesCenteredHeader(context, l10n.createSpace),
            Expanded(
              child: _created == null
                  ? _form(l10n, theme, scheme)
                  : _success(l10n, theme, scheme),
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
          children: [
            Text(
              l10n.startHousehold,
              style: theme.textTheme.displaySmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppTheme.gutterXs),
            Text(
              l10n.startHouseholdBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.gutterMd),
            LedgerCard(
              spacing: AppTheme.gutterMd,
              children: [
                InputField(
                  label: l10n.spaceNameLabel,
                  hint: 'Maadi Apartment',
                  controller: _nameController,
                  autofocus: true,
                  errorText: _nameError,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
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
                            child: _CurrencyCell(
                              code: kSpaceCurrencies[i],
                              name: _currencyName(l10n, kSpaceCurrencies[i]),
                              selected: _currency == kSpaceCurrencies[i],
                              onTap: () => setState(
                                () => _currency = kSpaceCurrencies[i],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: 48,
                  child: PillButton(
                    l10n.createSpace,
                    onPressed: _busy ? null : () => _submit(l10n),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _success(AppLocalizations l10n, ThemeData theme, ColorScheme scheme) {
    final created = _created!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppTheme.gutterLg),
            Text(
              l10n.spaceReady(created.name),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppTheme.gutterXs),
            Text(
              l10n.spaceReadyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.gutterLg),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: PillButton(
                l10n.openSpaceHome,
                onPressed: () => context.go(AppRoutes.home),
              ),
            ),
            const SizedBox(height: AppTheme.gutterSm),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: PillButton(
                l10n.inviteMembers,
                variant: PillButtonVariant.secondary,
                onPressed: () =>
                    context.push(AppRoutes.spaceInvite(created.id)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _currencyName(AppLocalizations l10n, String code) => switch (code) {
    kCurrencyEgp => l10n.currencyEgpName,
    kCurrencySar => l10n.currencySarName,
    kCurrencyUsd => l10n.currencyUsdName,
    _ => code,
  };
}

/// One cell of the 3-way currency grid (B3: code over name, selected =
/// solid primary, rest = quiet outlined surface).
class _CurrencyCell extends StatelessWidget {
  const _CurrencyCell({
    required this.code,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.gutterMd,
                vertical: AppTheme.gutterSm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    code,
                    style: AppTheme.monoMdOf(context)?.copyWith(
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
