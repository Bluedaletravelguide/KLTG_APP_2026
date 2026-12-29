import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/passport/passport_view_model.dart';
import 'package:kltheguide/l10n/category_names.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// The design's segmented control.
class PassportTabs extends StatelessWidget {
  const PassportTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PassportSection selected;
  final ValueChanged<PassportSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.brightness == Brightness.dark
            ? c.surfaceContainer
            : c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          children: [
            for (final section in PassportSection.values) ...[
              if (section.index > 0) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _Pill(
                  label: switch (section) {
                    PassportSection.stamps => s.passportStamps,
                    PassportSection.badges => s.passportBadges,
                    PassportSection.rewards => s.rewardsTitle,
                  },
                  selected: section == selected,
                  background: section == selected
                      ? BrandConfig.navy
                      : Colors.transparent,
                  foreground: section == selected
                      ? BrandConfig.onNavy
                      : c.onSurfaceVariant,
                  onTap: () => onSelected(section),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "3 of 12 partner badges", with the server's numbers.
class BadgesStrip extends StatelessWidget {
  const BadgesStrip({super.key, required this.collected, required this.total});

  final int collected;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(Icons.workspace_premium, size: 22, color: c.onPrimaryContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppLocalizations.of(context).passportBadgesProgress(collected, total),
              style: AppTextStyles.textTheme.labelLarge
                  ?.copyWith(color: c.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// "All" and the server's categories, in one scrolling row.
class BadgeCategoryChips extends StatelessWidget {
  const BadgeCategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;

  /// Null for all.
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none, // Scrolls up to the screen's edges.
      child: Row(
        children: [
          for (final category in [null, ...categories]) ...[
            if (category != null) const SizedBox(width: AppSpacing.sm),
            _Pill(
              label: category == null
                  ? s.passportBadgesAll
                  : categoryName(s, category),
              selected: category == selected,
              background: category == selected
                  ? c.primaryContainer
                  : Colors.transparent,
              foreground:
                  category == selected ? c.onPrimaryContainer : c.onSurface,
              border: category == selected
                  ? BorderSide.none
                  : BorderSide(color: c.outlineVariant),
              onTap: () => onSelected(category),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.border = BorderSide.none,
  });

  final String label;
  final bool selected;
  final Color background;
  final Color foreground;
  final BorderSide border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: background,
        shape: StadiumBorder(side: border),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                // Three tabs with large text: smaller, never cut.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.textTheme.labelMedium
                        ?.copyWith(color: foreground),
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
