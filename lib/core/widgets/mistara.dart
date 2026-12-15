import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import 'button.dart';

/// Section heading — title-voice text in primary over a hairline rule.
/// No kicker/eyebrow: hierarchy comes from weight, color and rule.
class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.text, {
    super.key,
    this.trailing,
    this.first = false,
  });

  final String text;
  final Widget? trailing;

  /// First heading on a screen needs less top space (more space above a
  /// heading than below it still holds via the bottom gap).
  final bool first;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, first ? 16 : 28, 20, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 6),
          Container(height: 1, color: theme.colorScheme.outline),
        ],
      ),
    );
  }
}

/// Stamp-like state mark: squared, outline-only, letterpress feel.
/// Filled variant is reserved for the committed/critical state (OUT).
class StatusStamp extends StatelessWidget {
  const StatusStamp(
    this.label, {
    super.key,
    required this.color,
    this.filled = false,
  });

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.12) : Colors.transparent,
        border: Border.all(color: color, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// Row-end chevron that points the way reading goes. Icons.chevron_right
/// carries matchTextDirection: true, so the framework mirrors it to point
/// left in RTL on its own — never flip it manually (that double-flips).
class FlowChevron extends StatelessWidget {
  const FlowChevron({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.chevron_right,
      size: size,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}

/// B3/B4 centered sub-header (back circle + centered `title-md` title on
/// the display face + balancing `w-11` spacer) — shared by the Spaces form
/// screens and the B4 inventory sub-screens (Add / Edit / Categories).
/// [fallbackPath] is where the back circle lands when the stack is empty.
Widget centeredHeader(
  BuildContext context,
  String title, {
  String fallbackPath = '/',
}) {
  final theme = Theme.of(context);
  return Padding(
    padding: const EdgeInsets.fromLTRB(
      AppTheme.pageMargin,
      AppTheme.gutterLg,
      AppTheme.pageMargin,
      0,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PillIconButton(
          icon: Icons.arrow_back,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(fallbackPath),
        ),
        const SizedBox(width: AppTheme.gutterSm),
        Expanded(
          child: Center(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: AppTheme.displayOf(context),
              ),
            ),
          ),
        ),
        const SizedBox(width: 44), // w-11 spacer balancing the back circle
      ],
    ),
  );
}

/// Contextual hint at the point of use. Dismissals persist per [flagKey]
/// so a hint never shows twice (respect dismissals — onboarding contract).
class DismissibleHint extends StatefulWidget {
  const DismissibleHint({
    super.key,
    required this.flagKey,
    required this.message,
  });

  final String flagKey;
  final String message;

  @override
  State<DismissibleHint> createState() => _DismissibleHintState();
}

class _DismissibleHintState extends State<DismissibleHint> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getBool(widget.flagKey) ?? false;
    if (mounted && !dismissed) setState(() => _visible = true);
  }

  Future<void> _dismiss() async {
    if (mounted) setState(() => _visible = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(widget.flagKey, true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final theme = Theme.of(context);
    // Full-bleed ruled band, not a card: top/bottom hairlines only (FORM:
    // ruled rows, never cards).
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 12, 0, 4),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outline),
          bottom: BorderSide(color: theme.colorScheme.outline),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).hintDismiss,
            icon: const Icon(Icons.close, size: 18),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: _dismiss,
          ),
        ],
      ),
    );
  }
}

/// Empty state with an answer to what/why/how + a linework illustration
/// (never a bare blank page or a lone icon).
class EmptyLedger extends StatelessWidget {
  const EmptyLedger({
    super.key,
    required this.art,
    required this.title,
    required this.body,
    this.action,
  });

  final Widget art;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            art,
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 22), action!],
          ],
        ),
      ),
    );
  }
}

/// B6 empty-state icon disc (`w-12 h-12 rounded-full`, 24px glyph) —
/// the `art` slot for [EmptyLedger] on surfaces without bespoke art.
class IconCircle extends StatelessWidget {
  const IconCircle(
    this.icon, {
    super.key,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: 24, color: foreground),
    );
  }
}
