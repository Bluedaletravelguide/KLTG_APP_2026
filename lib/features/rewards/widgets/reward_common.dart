import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/l10n/l10n.dart';

const rewardSheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)));

ButtonStyle rewardAccentButton(BuildContext context) => FilledButton.styleFrom(
      backgroundColor: context.tokenExtraColors.accent,
      foregroundColor: context.tokenExtraColors.onAccent,
      minimumSize: const Size.fromHeight(48),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.textTheme.labelLarge,
    );

ButtonStyle rewardNavyButton({double height = AppSpacing.minTouch}) =>
    FilledButton.styleFrom(
      backgroundColor: BrandConfig.navy,
      foregroundColor: BrandConfig.onNavy,
      minimumSize: Size(0, height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.textTheme.labelMedium,
    );

ButtonStyle rewardOutlinedButton(BuildContext context,
        {double height = AppSpacing.minTouch}) =>
    OutlinedButton.styleFrom(
      foregroundColor: context.tokenColors.onSurface,
      side: BorderSide(color: context.tokenColors.outlineVariant),
      minimumSize: Size(0, height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.textTheme.labelLarge,
    );

/// The top bar of the pages above the Passport.
AppBar rewardAppBar(BuildContext context, String title,
    {List<Widget>? actions}) {
  final c = context.tokenColors;
  return AppBar(
    backgroundColor: c.surface,
    foregroundColor: c.onSurface,
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
    title: Text(title,
        style:
            AppTextStyles.textTheme.titleLarge?.copyWith(color: c.onSurface)),
    actions: actions,
  );
}

/// "You're offline. Showing ...".
class RewardOfflineNote extends StatelessWidget {
  const RewardOfflineNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Row(
      children: [
        Icon(Icons.cloud_off, size: 18, color: c.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text,
              style: AppTextStyles.textTheme.bodyMedium
                  ?.copyWith(color: c.onSurfaceVariant)),
        ),
      ],
    );
  }
}

/// An error, or "nothing here", in place of the content.
class RewardMessage extends StatelessWidget {
  const RewardMessage({
    super.key,
    required this.icon,
    required this.text,
    this.onRetry,
  });

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.section * 2),
      child: Column(
        children: [
          Icon(icon, size: 48, color: c.onSurfaceVariant),
          const SizedBox(height: AppSpacing.md),
          Text(text,
              textAlign: TextAlign.center,
              style: AppTextStyles.textTheme.bodyLarge
                  ?.copyWith(color: c.onSurfaceVariant)),
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onRetry,
              style: rewardOutlinedButton(context),
              child: Text(AppLocalizations.of(context).exploreRetry),
            ),
          ],
        ],
      ),
    );
  }
}

/// The partner's logo on a light tile; a gift when there is none.
class PartnerLogo extends StatelessWidget {
  const PartnerLogo({
    super.key,
    required this.url,
    this.size = 44,
    this.greyed = false,
  });

  final String? url;
  final double size;
  final bool greyed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final fallback = Icon(Icons.redeem,
        size: size / 2,
        color: greyed ? c.onSurfaceVariant : c.onSecondaryContainer);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          // Logos are made for a white background.
          color: url != null
              ? Colors.white
              : greyed
                  ? c.surfaceContainerHigh
                  : c.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: url == null
            ? fallback
            : CachedNetworkImage(
                imageUrl: url!,
                cacheManager: AppImageCache.instance,
                fit: BoxFit.contain,
                errorWidget: (_, __, ___) => ColoredBox(
                  color: greyed ? c.surfaceContainerHigh : c.secondaryContainer,
                  child: fallback,
                ),
              ),
      ),
    );
  }
}
