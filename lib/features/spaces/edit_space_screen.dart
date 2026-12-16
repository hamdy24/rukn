import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/routing/app_nav.dart';
import '../../core/routing/app_routes.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import 'edit_space_form.dart';
import 'edit_space_skeleton.dart';
import 'space_model.dart';
import 'spaces_providers.dart';
import 'spaces_screen.dart';

/// B3 "Edit Space" (FR-SPC-02) route shell: resolves the Space from the
/// live list and picks between the not-found state, the loading skeleton
/// and [EditSpaceForm] (which owns the form, its state and its behaviour).
///
/// Backend: `SpacesRepository.updateSpace` — member-level UPDATE, RLS
/// `spaces_update_member` (migration 0013). Both roles edit, matching the
/// design's non-gated Edit pill.
class EditSpaceScreen extends ConsumerWidget {
  const EditSpaceScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.value ?? const <Space>[];
    Space? space;
    for (final s in spaces) {
      if (s.id == spaceId) {
        space = s;
        break;
      }
    }
    final resolved = space;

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
                        onPressed: () => AppNav.go(context, AppRoutes.home),
                      ),
                    )
                  : resolved == null
                  ? const EditSpaceSkeleton()
                  : EditSpaceForm(space: resolved),
            ),
          ],
        ),
      ),
    );
  }
}
