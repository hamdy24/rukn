import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

/// Temporary shell landing screen — replaced by the real dashboard in M1+.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.homePlaceholder,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
