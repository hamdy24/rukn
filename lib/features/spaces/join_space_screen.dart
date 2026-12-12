import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../l10n/generated/app_localizations.dart';
import 'space_model.dart';
import 'spaces_providers.dart';
import 'spaces_screen.dart';

/// B3 "Join Space" (FR-SPC-03): hero + 6-character mono code field with
/// the design's invalid-code field error and offline banner, then the
/// "Joined" success view.
///
/// State mapping (B3 preview states): *Invalid Code* → field error (the
/// RPC raises `Invalid invite code`); *Network Error* → secondary banner
/// (heuristic — no connectivity API exists, D-008); *Expired* → not
/// implemented (the backend has no code expiry — flagged for Stage 8).
class JoinSpaceScreen extends ConsumerStatefulWidget {
  const JoinSpaceScreen({super.key});

  @override
  ConsumerState<JoinSpaceScreen> createState() => _JoinSpaceScreenState();
}

class _JoinSpaceScreenState extends ConsumerState<JoinSpaceScreen> {
  final _codeController = TextEditingController();
  String? _fieldError;
  bool _offlineBanner = false;
  bool _joining = false;
  Space? _joined;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  bool _looksOffline(String message) =>
      message.contains('SocketException') ||
      message.contains('ClientException') ||
      message.contains('TimeoutException') ||
      message.contains('Failed host lookup') ||
      message.contains('Connection closed') ||
      message.contains('Network is unreachable') ||
      message.contains('No address associated');

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.trim().toUpperCase();
    if (code.length != 6) {
      setState(() {
        _fieldError = l10n.joinInvalid;
        _offlineBanner = false;
      });
      return;
    }
    setState(() {
      _fieldError = null;
      _offlineBanner = false;
      _joining = true;
    });
    try {
      final repo = ref.read(spacesRepositoryProvider);
      // Snapshot the before-ids so the joined Space can be named on the
      // success view: the RPC returns only its id, and diffing the two
      // reads keeps this screen UI-only (no repository change).
      final beforeIds = (await repo.listMySpaces()).map((s) => s.id).toSet();
      await repo.joinByCode(code: code);
      final after = await repo.listMySpaces();
      final fresh = after.where((s) => !beforeIds.contains(s.id));
      final joined = fresh.isEmpty ? null : fresh.first;
      ref.invalidate(spacesProvider);
      if (!mounted) return;
      setState(() {
        _joining = false;
        _joined = joined;
      });
    } catch (e) {
      if (!mounted) return;
      final message = '$e';
      if (message.contains('Invalid invite code')) {
        setState(() {
          _joining = false;
          _fieldError = l10n.joinInvalid;
        });
      } else if (_looksOffline(message)) {
        setState(() {
          _joining = false;
          _offlineBanner = true;
        });
      } else {
        setState(() => _joining = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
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
            spacesCenteredHeader(context, l10n.joinSpaceTitle),
            Expanded(
              child: _joined == null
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
              l10n.enterJoinCode,
              style: theme.textTheme.displaySmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppTheme.gutterXs),
            Text(
              l10n.enterJoinCodeBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (_offlineBanner) ...[
              const SizedBox(height: AppTheme.gutterMd),
              Container(
                padding: const EdgeInsets.all(AppTheme.gutterMd),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.wifi_off,
                      size: 18,
                      color: scheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    Expanded(
                      child: Text(
                        l10n.joinOffline,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppTheme.gutterMd),
            LedgerCard(
              spacing: AppTheme.gutterMd,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6, // gap-1.5
                  children: [
                    Text(
                      l10n.codeFieldLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _fieldError == null
                            ? scheme.onSurfaceVariant
                            : scheme.error,
                      ),
                    ),
                    TextFormField(
                      controller: _codeController,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.done,
                      maxLength: 6,
                      style: AppTheme.monoMdOf(context)?.copyWith(
                        fontSize: 18,
                        letterSpacing: 4,
                        color: scheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.joinCodeHint,
                        hintStyle: AppTheme.monoMdOf(context)?.copyWith(
                          fontSize: 18,
                          letterSpacing: 4,
                          color: scheme.outline,
                        ),
                        errorText: _fieldError,
                        errorMaxLines: 2,
                        counterText: '',
                      ),
                      onChanged: (_) {
                        if (_fieldError != null || _offlineBanner) {
                          setState(() {
                            _fieldError = null;
                            _offlineBanner = false;
                          });
                        }
                      },
                      onFieldSubmitted: (_) => _submit(),
                    ),
                  ],
                ),
                SizedBox(
                  height: 48,
                  child: _JoinSubmitButton(
                    label: l10n.joinSpace,
                    busy: _joining,
                    onPressed: _submit,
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
    final joined = _joined;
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
                Icons.group_add,
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppTheme.gutterLg),
            Text(
              joined == null
                  ? l10n.joinedSpaceGeneric
                  : l10n.joinedSpace(joined.name),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppTheme.gutterXs),
            Text(
              l10n.joinedSpaceBody,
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
          ],
        ),
      ),
    );
  }
}

/// Primary pill with the design's in-button joining spinner (`js-spin`):
/// keeps the solid-primary look while busy (PillButton's disabled style
/// would dim it), and blocks double submits.
class _JoinSubmitButton extends StatelessWidget {
  const _JoinSubmitButton({
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 48,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary,
          disabledForegroundColor: scheme.onPrimary,
          elevation: 1,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
        child: busy
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(label),
                ],
              )
            : Text(label),
      ),
    );
  }
}
