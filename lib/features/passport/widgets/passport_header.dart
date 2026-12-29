import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// The navy header with the batik pattern, running under the status bar:
/// whose passport, the points and the progress.
/// Numbers are the server's, and left out while unknown.
class PassportHeader extends StatelessWidget {
  const PassportHeader({
    super.key,
    required this.isMember,
    required this.name,
    required this.points,
    required this.passport,
  });

  final bool isMember;
  final String? name;
  final int? points;
  final StampPassport? passport;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    final city = AppConfig.passportName;
    final collected = passport?.collected;
    final total = passport?.total ?? 0;
    final title = !isMember
        ? city
        : name == null
            ? s.passportYours
            : s.passportOf(name!);

    final pill = !isMember || points == null
        ? null
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: extra.accent,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              s.passportPoints(points!),
              style: AppTextStyles.monoMedium.copyWith(
                color: extra.onAccent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          );

    return ClipRRect(
      borderRadius:
          const BorderRadius.vertical(bottom: Radius.circular(AppRadius.xxl)),
      child: ColoredBox(
        color: BrandConfig.navy,
        child: CustomPaint(
          painter: const _BatikPainter(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                MediaQuery.paddingOf(context).top + AppSpacing.xl,
                AppSpacing.page,
                AppSpacing.section),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The points stay top right; the name gets the full width.
                if (isMember)
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(city.toUpperCase(),
                              style: text.labelMedium?.copyWith(
                                  color: BrandConfig.orange,
                                  letterSpacing: 0.6)),
                        ),
                      ),
                      if (pill != null) ...[
                        const SizedBox(width: AppSpacing.md),
                        pill,
                      ],
                    ],
                  ),
                Semantics(
                  header: true,
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineLarge
                          ?.copyWith(color: BrandConfig.onNavy)),
                ),
                if (collected != null && total > 0) ...[
                  const SizedBox(height: AppSpacing.md),
                  _Progress(collected: collected, total: total),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.collected, required this.total});

  final int collected;
  final int total;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final style = AppTextStyles.textTheme.labelMedium?.copyWith(
      color: AppColors.light.primaryContainer,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.passportProgress(collected, total, AppConfig.cityShort),
                style: style,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            // Rounded down: 100% only when every stamp is there.
            Text(s.passportPercent(collected * 100 ~/ total), style: style),
          ],
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: collected / total,
            minHeight: 10,
            borderRadius: BorderRadius.circular(AppRadius.full),
            color: BrandConfig.orange,
            backgroundColor: BrandConfig.onNavy.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }
}

/// The design's batik: a 32px grid of faint outlined diamonds.
class _BatikPainter extends CustomPainter {
  const _BatikPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 32.0;
    final paint = Paint()
      ..color = BrandConfig.onNavy.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke;
    for (var y = 0.0; y < size.height; y += cell) {
      for (var x = 0.0; x < size.width; x += cell) {
        canvas.drawPath(
          Path()
            ..moveTo(x + 16, y + 2)
            ..lineTo(x + 30, y + 16)
            ..lineTo(x + 16, y + 30)
            ..lineTo(x + 2, y + 16)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BatikPainter oldDelegate) => false;
}
