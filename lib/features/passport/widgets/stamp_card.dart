import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/widgets/stamp_badge.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// One place in the stamps grid.
class StampCard extends StatelessWidget {
  const StampCard({
    super.key,
    required this.place,
    required this.onTap,
    this.waitsForInk = false,
    this.drop,
  });

  final StampPlace place;
  final VoidCallback onTap;

  /// Just collected, but the stamp hasn't landed yet: still looks locked.
  final bool waitsForInk;

  /// The running stamp animation, 0 to 1; null when there is none.
  final Animation<double>? drop;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final inked = place.isStamped && !waitsForInk;
    final drop = this.drop;
    final at = place.stampedAt;

    return HomeCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: onTap,
      semanticLabel: [
        place.name,
        if (!inked)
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
              child: drop == null
                  ? StampBadge(place: place, isInked: inked)
                  : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        StampBadge(place: place, isInked: false),
                        StampDrop(
                          progress: drop,
                          child: StampBadge(place: place, isInked: true),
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
              style: AppTextStyles.textTheme.labelLarge
                  ?.copyWith(color: inked ? c.onSurface : c.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// The stamp coming down: big and see-through above the card, then landing
/// with a small bounce.
class StampDrop extends StatelessWidget {
  const StampDrop({super.key, required this.progress, required this.child});

  static const duration = Duration(milliseconds: 650);

  /// When the stamp first touches the card.
  static const landing = 0.55;

  final Animation<double> progress;
  final Widget child;

  static void haptic() => HapticFeedback.mediumImpact();

  static double _scale(double t) => t < landing
      ? 2.2 - 1.3 * Curves.easeInCubic.transform(t / landing)
      : 0.9 +
          0.1 *
              AppMotion.stampRevealCurve
                  .transform((t - landing) / (1 - landing));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (_, child) {
        final t = progress.value;
        final down = (t / landing).clamp(0.0, 1.0);
        return Opacity(
          opacity: Curves.easeOut.transform(down),
          child: Transform.rotate(
            angle: -0.25 * (1 - down),
            child: Transform.scale(scale: _scale(t), child: child),
          ),
        );
      },
    );
  }
}
