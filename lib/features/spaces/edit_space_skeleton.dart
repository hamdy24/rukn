import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Loading state for Edit Space: one static skeleton card (never a spinner
/// — see [SpacesScreen]'s skeleton rule). Screen-specific, so it lives in
/// the feature directory per the widget-extraction rule (PR #2 review).
class EditSpaceSkeleton extends StatelessWidget {
  const EditSpaceSkeleton({super.key});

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
