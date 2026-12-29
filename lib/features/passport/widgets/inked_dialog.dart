import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/widgets/partner_badge.dart';
import 'package:kltheguide/features/passport/widgets/stamp_badge.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_celebration.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// After the stamp has landed (design: "Stamped!"): the points, count and
/// new balance the server sent, and the all-stamps celebration when this
/// was the last one.
class InkedDialog extends StatelessWidget {
  const InkedDialog({super.key, required this.place, required this.result});

  final StampPlace place;
  final CheckInResult result;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final complete = result.completesPassport;

    return Stack(
      children: [
        _EarnedDialog(
          mark: const _StampedMark(),
          title: s.passportInked(place.name),
          balance: result.balance,
          children: [
            _Earned(result: result),
            if (complete) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                  s.passportCompleteTitle(
                      result.total!, AppConfig.cityShort),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.textTheme.titleMedium
                      ?.copyWith(color: c.onSurface)),
            ],
            if (result.bonusPoints > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              HomeChip(
                label: s.passportCompleteBonus(result.bonusPoints),
                background: extra.accent,
                foreground: extra.onAccent,
              ),
            ],
          ],
        ),
        if (complete) const Positioned.fill(child: QuizCelebration()),
      ],
    );
  }
}

/// After a partner badge has popped up: the badge and what the server gave.
class BadgeEarnedDialog extends StatelessWidget {
  const BadgeEarnedDialog({
    super.key,
    required this.place,
    required this.color,
    required this.result,
  });

  final PartnerPlace place;
  final Color color;
  final CheckInResult result;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return _EarnedDialog(
      mark: PartnerBadge(place: place, color: color, isEarned: true, size: 128),
      title: s.passportBadgeEarned(result.stampPoints),
      balance: result.balance,
      children: [
        Text(place.name,
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(color: c.onSurface)),
        if (result.collected != null && result.total != null)
          Text(s.passportBadgesProgress(result.collected!, result.total!),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
      ],
    );
  }
}

/// The success dialog's frame: [mark], [title], [children], the new balance
/// and "Keep exploring".
class _EarnedDialog extends StatelessWidget {
  const _EarnedDialog({
    required this.mark,
    required this.title,
    required this.balance,
    required this.children,
  });

  final Widget mark;
  final String title;
  final int? balance;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Dialog(
      backgroundColor: homeCardColor(c),
      insetPadding: const EdgeInsets.all(AppSpacing.page),
      constraints: const BoxConstraints(maxWidth: 320),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            mark,
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                textAlign: TextAlign.center,
                style: text.headlineMedium?.copyWith(color: c.onSurface)),
            const SizedBox(height: AppSpacing.lg),
            ...children,
            if (balance != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(s.passportNewBalance(balance!),
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: BrandConfig.navy,
                foregroundColor: BrandConfig.onNavy,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                shape: const StadiumBorder(),
                textStyle: text.labelLarge,
              ),
              child: Text(s.passportKeepExploring),
            ),
          ],
        ),
      ),
    );
  }
}

/// "You earned **+20 Passport points**. 1 of 3 stamps collected!"
class _Earned extends StatelessWidget {
  const _Earned({required this.result});

  final CheckInResult result;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final points = s.passportEarnedPoints(result.stampPoints);
    final sentence = s.passportEarned(points);
    final at = sentence.indexOf(points);
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: sentence.substring(0, at)),
        TextSpan(
          text: points,
          style: TextStyle(color: c.secondary, fontWeight: FontWeight.w700),
        ),
        TextSpan(text: sentence.substring(at + points.length)),
        if (result.collected != null && result.total != null)
          TextSpan(
              text: ' '
                  '${s.passportCollectedCount(result.collected!, result.total!)}'),
      ]),
      textAlign: TextAlign.center,
      style: AppTextStyles.textTheme.bodyMedium
          ?.copyWith(color: c.onSurfaceVariant),
    );
  }
}

/// The design's orange "STAMPED!" ring. A light circle in dark mode too,
/// so its navy ink stays readable.
class _StampedMark extends StatelessWidget {
  const _StampedMark();

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.light.primary;
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -0.105, // -6 degrees
        child: CustomPaint(
          foregroundPainter:
              const DashedCirclePainter(BrandConfig.orange, stroke: 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                  AppColors.light.secondaryContainer.withValues(alpha: 0.4),
                  Colors.white),
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 112,
              child: MediaQuery.withNoTextScaling(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.approval_outlined, size: 34, color: ink),
                    Text(
                      AppLocalizations.of(context).passportStamped,
                      style: AppTextStyles.monoMedium.copyWith(
                          color: ink,
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
