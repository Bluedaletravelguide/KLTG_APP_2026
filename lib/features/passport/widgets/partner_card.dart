import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/widgets/partner_badge.dart';
import 'package:kltheguide/features/passport/widgets/stamp_badge.dart';
import 'package:kltheguide/l10n/category_names.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// One partner in the badges grid.
class PartnerCard extends StatelessWidget {
  const PartnerCard({
    super.key,
    required this.place,
    required this.color,
    required this.onTap,
    this.waitsForPop = false,
    this.pop,
  });

  final PartnerPlace place;
  final Color color;
  final VoidCallback onTap;

  /// Just earned, but the badge hasn't popped up yet: still looks locked.
  final bool waitsForPop;

  /// The running badge animation, 0 to 1; null when there is none.
  final Animation<double>? pop;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final earned = place.isCollected && !waitsForPop;
    final at = place.collectedAt;
    final pop = this.pop;

    return HomeCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: onTap,
      semanticLabel: [
        place.name,
        if (place.category != null) categoryName(s, place.category!),
        if (!earned)
          s.passportLocked
        else if (at != null)
          s.passportCollectedOn(stampDateLabel(s, at))
        else
          s.passportCollected,
      ].join(', '),
      child: ExcludeSemantics(
        child: Column(
          children: [
            // Scales down on narrow phones.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: pop == null
                  ? PartnerBadge(place: place, color: color, isEarned: earned)
                  : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PartnerBadge(
                            place: place, color: color, isEarned: false),
                        BadgePop(
                          progress: pop,
                          child: PartnerBadge(
                              place: place, color: color, isEarned: true),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              place.name,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: text.labelLarge
                  ?.copyWith(color: earned ? c.onSurface : c.onSurfaceVariant),
            ),
            if (place.category != null)
              Text(
                categoryName(s, place.category!),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(color: c.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}

/// A new badge growing out of its locked one, a little too big at first,
/// then a shine running over it.
class BadgePop extends StatelessWidget {
  const BadgePop({super.key, required this.progress, required this.child});

  static const duration = Duration(milliseconds: 900);

  /// When the badge has its full size; the shine starts here.
  static const landing = 0.45;

  final Animation<double> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (_, child) {
        final t = progress.value;
        final grow = AppMotion.stampRevealCurve
            .transform((t / landing).clamp(0.0, 1.0));
        // From left of the badge to right of it.
        final shine = -3 + 6 * ((t - landing) / (1 - landing)).clamp(0.0, 1.0);
        return Transform.scale(
          scale: grow,
          child: Stack(
            children: [
              child!,
              Positioned.fill(
                child: ClipOval(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(shine - 0.8, -0.4),
                        end: Alignment(shine + 0.8, 0.4),
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.75),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
