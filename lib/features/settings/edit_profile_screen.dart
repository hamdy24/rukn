import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/input_field.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import 'settings_widgets.dart';

/// B8 Edit Profile & States — display-name edit over the existing
/// `auth.updateUser` capability; email is read-only (design: "Email changes
/// are not supported in this version"). Banner states mirror the design's
/// preview strip: saved / save failed, with Save locked until a change.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  final TextEditingController _email = TextEditingController();

  String? _nameError;
  SettingsBannerTone? _banner;
  String? _bannerMessage;
  bool _busy = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    final metadataName = (user?.userMetadata?['display_name'] as String?)
        ?.trim();
    _name = TextEditingController(
      text: (metadataName == null || metadataName.isEmpty)
          ? (user?.email ?? '')
          : metadataName,
    );
    _email.text = user?.email ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (_nameError == null && _banner == null && !_saved) return;
    setState(() {
      _nameError = null;
      _banner = null;
      _bannerMessage = null;
      _saved = false;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = l10n.nameEmpty;
        _banner = null;
        _bannerMessage = null;
      });
      return;
    }
    setState(() {
      _nameError = null;
      _busy = true;
    });
    try {
      await ref.read(authRepositoryProvider).updateUser(displayName: name);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _saved = true;
        _banner = SettingsBannerTone.success;
        _bannerMessage = l10n.profileSaved;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _banner = SettingsBannerTone.error;
        _bannerMessage = l10n.profileFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppTheme.gutterLg,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
                ),
                child: settingsHeader(
                  context,
                  title: l10n.editProfile,
                  subtitle: l10n.accountDetails,
                  fallbackPath: AppRoutes.settingsProfile,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppTheme.gutterMd,
                  children: [
                    if (_banner != null)
                      SettingsBanner(tone: _banner!, message: _bannerMessage!),
                    LedgerCard(
                      spacing: AppTheme.gutterMd,
                      children: [
                        InputField(
                          label: l10n.displayName,
                          controller: _name,
                          errorText: _nameError,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _onChanged(),
                        ),
                        InputField(
                          label: l10n.emailIdentifier,
                          controller: _email,
                          enabled: false,
                          helper: l10n.emailReadonlyBody,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: PillButton(
                                  l10n.cancel,
                                  variant: PillButtonVariant.tertiary,
                                  onPressed: _busy
                                      ? null
                                      : () => context.canPop()
                                            ? context.pop()
                                            : context.go(
                                                AppRoutes.settingsProfile,
                                              ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppTheme.gutterSm),
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: PillButton(
                                  l10n.saveChanges,
                                  busy: _busy,
                                  onPressed: _saved ? null : _save,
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
            ],
          ),
        ),
      ),
    );
  }
}
