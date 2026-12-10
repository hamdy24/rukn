import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/chip.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/ledger_art.dart';
import '../../l10n/generated/app_localizations.dart';
import 'auth_providers.dart';

/// B2 auth (FR-AUTH-01): one screen, four reachable modes restyled to the
/// Batch-2 designs — Sign In, Create Account, Password Recovery (form →
/// sent), and Email Confirmation. Mechanics are preserved: same repository
/// calls, navigation still via the auth-state route guard.
///
/// Design-faithful choices (Feature Impact Register / D-014):
/// * Google Sign-In keeps its slot as the design's disabled "Coming soon"
///   placeholder (FR-AUTH-01's second path, deferred by hamdy).
/// * "Preview states" strips are mockup artifacts (J-9) — stripped.
/// * The Reset-Password (choose new password) design screen only works
///   through an emailed deep link; the app has no deep-link wiring yet
///   (native config = separate gate), so that mode is not built — flagged.
/// * Sign-up's Full name feeds `raw_user_meta_data.display_name`, which
///   the profiles trigger (migration 0001) already copies — no backend
///   change. With confirm-email off (hamdy's Supabase setting) signUp
///   returns a session and the guard navigates; the success/Confirm path
///   renders only when the project requires confirmation.
/// * Sign-up enforces the design's 8-char + letters/numbers rule; sign-in
///   only requires a password (design has no strength rule there).

enum _Mode { signIn, signUp, forgot, confirm }

enum _BannerTone { error, success, offline }

/// Status banner (design `banner`): error-container / primary-container /
/// secondary-container, 18px icon + `label-sm` title + `body-sm` body.
class _Banner {
  const _Banner({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final _BannerTone tone;
  final String? title; // null = message-only feedback (Confirm resend)
  final String body;

  /// Inline link at the end of the body ("Open confirmation").
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// Email/password sign-in and sign-up (FR-AUTH-01) in the B2 design shell.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  _Mode _mode = _Mode.signIn;
  bool _busy = false; // main submit (any mode)
  bool _resending = false; // Confirm-mode resend
  bool _obscurePw = true;
  bool _obscureConfirm = true;
  bool _sent = false; // Forgot: sent view
  bool _resent = false; // Forgot: resent toast
  bool _signedUpPending = false; // Sign-up without session → success banner
  _Banner? _banner; // error/offline/success banner under the title block
  _Banner? _feedback; // Confirm-mode resend feedback (inside the card)
  String? _emailErr;
  String? _pwErr;
  String? _pw2Err;

  static final _emailRe = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _validEmail(String v) => _emailRe.hasMatch(v);

  void _goMode(_Mode m) {
    setState(() {
      _mode = m;
      _banner = null;
      _feedback = null;
      _emailErr = null;
      _pwErr = null;
      _pw2Err = null;
      _busy = false;
      _resending = false;
      _sent = false;
      _resent = false;
    });
  }

  void _toggleLocale() => ref.read(localeProvider.notifier).toggle();
  void _togglePw() => setState(() => _obscurePw = !_obscurePw);
  void _toggleConfirm() => setState(() => _obscureConfirm = !_obscureConfirm);

  // ---------------------------------------------------------------- submit

  Future<void> _signIn() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    setState(() {
      _emailErr = email.isEmpty
          ? l10n.authErrEmailRequired
          : (_validEmail(email) ? null : l10n.authErrEmailInvalid);
      _pwErr = _passwordController.text.isEmpty ? l10n.authErrPwRequired : null;
      _banner = null;
    });
    if (_emailErr != null || _pwErr != null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: _passwordController.text);
      // Navigation happens via the auth-state route guard.
    } catch (e) {
      if (mounted) _handleFailure(e, _Mode.signIn);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signUp() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final pw = _passwordController.text;
    setState(() {
      _emailErr = email.isEmpty
          ? l10n.authErrEmailRequired
          : (_validEmail(email) ? null : l10n.authErrEmailShort);
      _pwErr = _regPwError(pw, l10n);
      _pw2Err = _confirmController.text == pw ? null : l10n.authErrMismatch;
      _banner = null;
      _signedUpPending = false;
    });
    if (_emailErr != null || _pwErr != null || _pw2Err != null) return;
    setState(() => _busy = true);
    try {
      final hasSession = await ref
          .read(authRepositoryProvider)
          .signUp(
            email: email,
            password: pw,
            displayName: _nameController.text.trim(),
          );
      if (!mounted) return;
      // No session ⇒ the project requires email confirmation first; show
      // the design's "Account created!" banner (Confirm path).
      if (!hasSession) setState(() => _signedUpPending = true);
    } catch (e) {
      if (mounted) _handleFailure(e, _Mode.signUp);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendReset() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    setState(() {
      _emailErr = email.isEmpty
          ? l10n.authErrEmailRequired
          : (_validEmail(email) ? null : l10n.authErrEmailShort);
      _banner = null;
    });
    if (_emailErr != null) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).resetPassword(email: email);
      if (mounted) {
        setState(() {
          _sent = true;
          _resent = false;
        });
      }
    } catch (e) {
      if (mounted) _handleFailure(e, _Mode.forgot);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendReset() async {
    setState(() {
      _busy = true;
      _banner = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(email: _emailController.text.trim());
      if (mounted) setState(() => _resent = true);
    } catch (e) {
      if (mounted) _handleFailure(e, _Mode.forgot);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendConfirmation() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _resending = true;
      _feedback = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .resendConfirmation(email: _emailController.text.trim());
      if (mounted) {
        setState(
          () => _feedback = _Banner(
            icon: Icons.check_circle_outline,
            tone: _BannerTone.success,
            title: null,
            body: l10n.authConfirmResent,
          ),
        );
      }
    } catch (_) {
      // The design's only resend-error state is the connection copy.
      if (mounted) {
        setState(
          () => _feedback = _Banner(
            icon: Icons.wifi_off,
            tone: _BannerTone.offline,
            title: null,
            body: l10n.authConfirmResendErr,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  // --------------------------------------------------------------- failure

  String? _regPwError(String v, AppLocalizations l10n) {
    final hasLetter = RegExp(r'\p{L}', unicode: true).hasMatch(v);
    final hasDigit = RegExp(r'\p{N}', unicode: true).hasMatch(v);
    return (v.length >= 8 && hasLetter && hasDigit) ? null : l10n.authErrWeakPw;
  }

  /// Network-level failures carry the design's offline banner; server
  /// auth errors get the designed per-flow copy; anything else falls to
  /// the generic error banner (copy not specified by the designs).
  void _handleFailure(Object e, _Mode mode) {
    final l10n = AppLocalizations.of(context);
    if (mode == _Mode.signIn && e.toString().contains('Invalid login')) {
      setState(
        () => _banner = _Banner(
          icon: Icons.lock_outline,
          tone: _BannerTone.error,
          title: l10n.authWrongCreds,
          body: l10n.authWrongCredsBody,
        ),
      );
      return;
    }
    if (_isOffline(e)) {
      final (String title, String body) = switch (mode) {
        _Mode.signIn => (l10n.authOfflineTitle, l10n.authOfflineSignIn),
        _Mode.signUp => (l10n.authOfflineSignUpTitle, l10n.authOfflineSignUp),
        _ => (l10n.authOfflineTitle, l10n.authOfflineForgot),
      };
      setState(
        () => _banner = _Banner(
          icon: Icons.wifi_off,
          tone: _BannerTone.offline,
          title: title,
          body: body,
        ),
      );
      return;
    }
    final (String title, String body) = mode == _Mode.signIn
        ? (l10n.authFailTitle, l10n.authFailBody)
        : (l10n.authErrTitle, l10n.authErrBody);
    setState(
      () => _banner = _Banner(
        icon: Icons.error_outline,
        tone: _BannerTone.error,
        title: title,
        body: body,
      ),
    );
  }

  bool _isOffline(Object e) {
    // Supabase unconfigured (StateError) is not a connectivity problem.
    if (e is StateError) return false;
    if (e is! AuthException) return true; // socket / timeout / client
    final msg = e.message.toLowerCase();
    return msg.contains('failed to fetch') ||
        msg.contains('network') ||
        msg.contains('connection') ||
        msg.contains('timed out') ||
        msg.contains('socket');
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.pageMargin,
                    vertical: AppTheme.gutterLg,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(l10n),
                        switch (_mode) {
                          _Mode.signIn => _signInSection(l10n),
                          _Mode.signUp => _signUpSection(l10n),
                          _Mode.forgot =>
                            _sent ? _sentCard(l10n) : _forgotSection(l10n),
                          _Mode.confirm => _confirmCard(l10n),
                        },
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------- header

  Widget _header(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final backIcon = Directionality.of(context) == TextDirection.ltr
        ? Icons.arrow_back
        : Icons.arrow_forward; // design AR flips the back arrow
    final localePill = PillChip(
      l10n.languageToggle,
      flat: true,
      onTap: _toggleLocale,
    );
    return switch (_mode) {
      _Mode.signIn => Row(
        children: [
          const RuknBrandDisc(size: 36),
          const SizedBox(width: AppTheme.gutterSm),
          const RuknWordmark(),
          const Spacer(),
          localePill,
        ],
      ),
      _Mode.signUp => Row(
        children: [
          PillIconButton(
            icon: backIcon,
            tooltip: l10n.authBack,
            onPressed: () => _goMode(_Mode.signIn),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          Expanded(
            child: Center(
              child: Text(
                l10n.authSignUpTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          localePill,
        ],
      ),
      _Mode.forgot => _titledHeader(
        l10n.authForgotTitle,
        backIcon,
        () => _goMode(_Mode.signIn),
        l10n.authBack,
      ),
      _Mode.confirm => _titledHeader(
        l10n.authConfirmTitle,
        backIcon,
        () => _goMode(_Mode.signUp),
        l10n.authBack,
      ),
    };
  }

  /// Back pill + centered `title-md` + balancing spacer (design headers).
  Widget _titledHeader(
    String title,
    IconData backIcon,
    VoidCallback onBack,
    String backTooltip,
  ) {
    final theme = Theme.of(context);
    return Row(
      children: [
        PillIconButton(icon: backIcon, tooltip: backTooltip, onPressed: onBack),
        const SizedBox(width: AppTheme.gutterSm),
        Expanded(
          child: Center(child: Text(title, style: theme.textTheme.titleMedium)),
        ),
        const SizedBox(width: 44, height: 44),
      ],
    );
  }

  // -------------------------------------------------------------- sections

  Widget _signInSection(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _titleBlock(l10n.authSignInHead, l10n.authSignInSub),
        const SizedBox(height: AppTheme.gutterMd),
        if (_banner != null) ...[
          _bannerView(_banner!),
          const SizedBox(height: AppTheme.gutterMd),
        ],
        _formCard([
          InputField(
            label: l10n.authEmailLabel,
            hint: l10n.authEmailHint,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            errorText: _emailErr,
            onChanged: (_) => setState(() => _emailErr = null),
          ),
          InputField(
            label: l10n.authPwLabel,
            hint: l10n.authPwHint,
            controller: _passwordController,
            obscureText: _obscurePw,
            autofillHints: const [AutofillHints.password],
            errorText: _pwErr,
            onChanged: (_) => setState(() => _pwErr = null),
            labelTrailing: _forgotLink(l10n),
            suffixIcon: IconButton(
              onPressed: _togglePw,
              tooltip: _obscurePw ? l10n.showPassword : l10n.hidePassword,
              icon: Icon(
                _obscurePw ? Icons.visibility : Icons.visibility_off,
                size: 20,
              ),
              color: scheme.onSurfaceVariant,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
          _submit(l10n.authSignInAction, l10n.authSignInBusy, _signIn),
          _divider(l10n),
          _googlePlaceholder(l10n.authGoogleSignIn, l10n.authComingSoon),
        ]),
        const SizedBox(height: AppTheme.gutterMd),
        _footer(
          l10n.authNewHere,
          l10n.authCreateAccountLink,
          () => _goMode(_Mode.signUp),
        ),
      ],
    );
  }

  Widget _signUpSection(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _titleBlock(l10n.authSignUpHead, l10n.authSignUpSub),
        const SizedBox(height: AppTheme.gutterMd),
        if (_signedUpPending) ...[
          _bannerView(
            _Banner(
              icon: Icons.check_circle_outline,
              tone: _BannerTone.success,
              title: l10n.authCreatedTitle,
              body: l10n.authCreatedBody,
              actionLabel: l10n.authOpenConfirmation,
              onAction: () => _goMode(_Mode.confirm),
            ),
          ),
          const SizedBox(height: AppTheme.gutterMd),
        ],
        if (_banner != null) ...[
          _bannerView(_banner!),
          const SizedBox(height: AppTheme.gutterMd),
        ],
        _formCard([
          InputField(
            label: l10n.authFullNameLabel,
            hint: l10n.authFullNameHint,
            controller: _nameController,
            textInputAction: TextInputAction.next,
          ),
          InputField(
            label: l10n.authEmailLabel,
            hint: l10n.authRegEmailHint,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            errorText: _emailErr,
            onChanged: (_) => setState(() => _emailErr = null),
          ),
          InputField(
            label: l10n.authPwLabel,
            hint: l10n.authRegPwHint,
            controller: _passwordController,
            obscureText: _obscurePw,
            autofillHints: const [AutofillHints.newPassword],
            errorText: _pwErr,
            onChanged: (_) => setState(() => _pwErr = null),
            suffixIcon: IconButton(
              onPressed: _togglePw,
              tooltip: _obscurePw ? l10n.showPassword : l10n.hidePassword,
              icon: Icon(
                _obscurePw ? Icons.visibility : Icons.visibility_off,
                size: 20,
              ),
              color: scheme.onSurfaceVariant,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
          InputField(
            label: l10n.authPw2Label,
            hint: l10n.authPw2Hint,
            controller: _confirmController,
            obscureText: _obscureConfirm,
            autofillHints: const [AutofillHints.newPassword],
            errorText: _pw2Err,
            onChanged: (_) => setState(() => _pw2Err = null),
            suffixIcon: IconButton(
              onPressed: _toggleConfirm,
              tooltip: _obscureConfirm ? l10n.showPassword : l10n.hidePassword,
              icon: Icon(
                _obscureConfirm ? Icons.visibility : Icons.visibility_off,
                size: 20,
              ),
              color: scheme.onSurfaceVariant,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
          _submit(l10n.authSignUpAction, l10n.authSignUpBusy, _signUp),
          _googlePlaceholder(l10n.authGoogleSignUp, l10n.authComingSoon),
        ]),
        const SizedBox(height: AppTheme.gutterMd),
        _footer(
          l10n.authHasAccount,
          l10n.authSignInLink,
          () => _goMode(_Mode.signIn),
        ),
      ],
    );
  }

  Widget _forgotSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _titleBlock(l10n.authForgotHead, l10n.authForgotSub),
        const SizedBox(height: AppTheme.gutterMd),
        if (_banner != null) ...[
          _bannerView(_banner!),
          const SizedBox(height: AppTheme.gutterMd),
        ],
        _formCard([
          InputField(
            label: l10n.authEmailLabel,
            hint: l10n.authEmailHint,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            errorText: _emailErr,
            onChanged: (_) => setState(() => _emailErr = null),
          ),
          _submit(l10n.authSendReset, l10n.authSending, _sendReset),
        ]),
      ],
    );
  }

  // ------------------------------------------------------------ sent / confirm

  /// "Reset email sent" card (design View 2): icon circle, title, the
  /// recipient echoed in bold, resent toast, Resend + Back actions.
  Widget _sentCard(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final email = _emailController.text.trim();
    return _actionCard([
      _bigIconCircle(Icons.forward_to_inbox),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.authResetSentTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: AppTheme.gutterXs),
          Text.rich(
            TextSpan(
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              children: [
                TextSpan(text: '${l10n.authResetSentPrefix} '),
                TextSpan(
                  text: email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      if (_resent)
        Container(
          padding: const EdgeInsets.all(AppTheme.gutterMd),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Text(
            l10n.authResetResent,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
      if (_banner != null) _bannerView(_banner!),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _widePill(
            PillButton(
              l10n.authResendReset,
              variant: PillButtonVariant.secondary,
              onPressed: _busy ? null : _resendReset,
            ),
          ),
          const SizedBox(height: AppTheme.gutterSm),
          _widePill(
            PillButton(
              l10n.authBackToSignIn,
              onPressed: () => _goMode(_Mode.signIn),
            ),
          ),
        ],
      ),
    ]);
  }

  /// "Check your inbox" card (design Email Confirmation): icon circle,
  /// title, recipient line, resend feedback, Resend + Back actions.
  Widget _confirmCard(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final email = _emailController.text.trim();
    return _actionCard([
      _bigIconCircle(Icons.mark_email_unread),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.authConfirmHead,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: AppTheme.gutterXs),
          Text.rich(
            TextSpan(
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              children: [
                TextSpan(text: '${l10n.authConfirmPrefix} '),
                TextSpan(
                  text: email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: l10n.authConfirmSuffix),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      if (_feedback != null) _bannerView(_feedback!),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _widePill(
            PillButton(
              _resending ? l10n.authSending : l10n.authResendConfirm,
              variant: PillButtonVariant.secondary,
              busy: _resending,
              onPressed: _resendConfirmation,
            ),
          ),
          const SizedBox(height: AppTheme.gutterSm),
          _widePill(
            PillButton(
              l10n.authBackToSignIn,
              onPressed: () => _goMode(_Mode.signIn),
            ),
          ),
        ],
      ),
    ]);
  }

  // -------------------------------------------------------------- fragments

  Widget _titleBlock(String head, String sub) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          head,
          style: theme.textTheme.displaySmall?.copyWith(
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: AppTheme.gutterXs),
        Text(
          sub,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _formCard(List<Widget> children) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTheme.gutterMd),
            children[i],
          ],
        ],
      ),
    );
  }

  /// Centered card shell for the Reset-email-sent / Confirm views.
  Widget _actionCard(List<Widget> children) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.gutterXl),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTheme.gutterLg),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _bigIconCircle(IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 32, color: scheme.onPrimaryContainer),
      ),
    );
  }

  Widget _submit(String label, String busyLabel, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: PillButton(
        _busy ? busyLabel : label,
        busy: _busy,
        onPressed: onPressed,
      ),
    );
  }

  Widget _widePill(Widget button) =>
      SizedBox(width: double.infinity, height: 48, child: button);

  Widget _divider(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
        ),
        const SizedBox(width: AppTheme.gutterMd),
        Text(
          l10n.authOr,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppTheme.gutterMd),
        Expanded(
          child: Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
        ),
      ],
    );
  }

  /// Disabled Google placeholder from the designs: G disc + label +
  /// "Coming soon" badge — FR-AUTH-01's second path stays visible
  /// (never-silently-remove) while OAuth client IDs are deferred.
  Widget _googlePlaceholder(String label, String badge) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      button: true,
      enabled: false,
      label: '$label, $badge',
      child: ExcludeSemantics(
        child: Container(
          height: 48,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  border: Border.all(color: scheme.outlineVariant),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  'G',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  badge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _forgotLink(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: _busy ? null : () => _goMode(_Mode.forgot),
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.primary,
        textStyle: theme.textTheme.labelSmall,
        minimumSize: const Size(0, 44),
        padding: EdgeInsets.zero,
      ),
      child: Text(l10n.authForgotLink),
    );
  }

  Widget _footer(String prefix, String link, VoidCallback onTap) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: EdgeInsets.zero,
        foregroundColor: scheme.onSurfaceVariant,
        textStyle: theme.textTheme.bodyMedium,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(prefix),
          Text(
            link,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerView(_Banner b) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color bg, Color fg) = switch (b.tone) {
      _BannerTone.error => (scheme.errorContainer, scheme.onErrorContainer),
      _BannerTone.success => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      _BannerTone.offline => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(b.icon, size: 18, color: fg),
          const SizedBox(width: AppTheme.gutterSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (b.title != null)
                  Text(
                    b.title!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (b.actionLabel == null)
                  Text(
                    b.body,
                    style: theme.textTheme.bodySmall?.copyWith(color: fg),
                  )
                else
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        b.body,
                        style: theme.textTheme.bodySmall?.copyWith(color: fg),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: b.onAction,
                        child: Text(
                          b.actionLabel!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
