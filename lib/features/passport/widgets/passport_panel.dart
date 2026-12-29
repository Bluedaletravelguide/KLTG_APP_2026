import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';

/// The design's card above the stamps: a round icon, then [child]. With
/// [highlighted], the orange outline of "You're near".
class PassportPanel extends StatelessWidget {
  const PassportPanel({
    super.key,
    required this.icon,
    required this.child,
    this.trailing,
    this.footer,
    this.highlighted = false,
  });

  final IconData icon;
  final Widget child;
  final Widget? trailing;

  /// Under the row, over the full width.
  final Widget? footer;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    // Large text needs the full width: the button goes below.
    final below = highlighted && context.hasLargeText;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: highlighted
            ? Border.all(color: BrandConfig.orange.withValues(alpha: 0.4))
            : null,
      ),
      child: HomeCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                // The same light circle in dark mode, as in the design.
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.light.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon,
                      size: 22, color: AppColors.light.onSecondaryContainer),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: child),
                if (trailing != null && !below) ...[
                  const SizedBox(width: AppSpacing.md),
                  // A long label wraps instead of squeezing out the text.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: trailing,
                  ),
                ],
              ],
            ),
            if (trailing != null && below) ...[
              const SizedBox(height: AppSpacing.md),
              trailing!,
            ],
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}
