import 'package:kltheguide/core/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// Passport figures for the member card.
class PassportSummary {
  const PassportSummary({
    required this.points,
    required this.stamps,
    required this.quizDaysPlayed,
  });

  /// Null while the balance is unknown: not shown then.
  final int? points;

  /// Null while unknown: not shown then.
  final int? stamps;

  /// Quiz days completed this week (Monday to Sunday; a missed day doesn't
  /// reset it). Null while unknown: not shown then.
  final int? quizDaysPlayed;
}

/// Design section 3: the navy "KL Passport" card with a faint songket
/// pattern. Members see their points, stamps and quiz days this week;
/// guests get an invitation to sign up instead.
class PassportCard extends StatelessWidget {
  const PassportCard.member({
    super.key,
    required PassportSummary this.summary,
    required this.onOpen,
  }) : onSignUp = null;

  const PassportCard.guest({super.key, required VoidCallback this.onSignUp})
      : summary = null,
        onOpen = null;

  final PassportSummary? summary;
  final VoidCallback? onOpen;
  final VoidCallback? onSignUp;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.xl);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          // Design: 0 8px 24px rgba(27,31,94,0.18)
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E1B1F5E),
              offset: Offset(0, 8),
              blurRadius: 24,
            ),
          ],
        ),
        child: Material(
          color: BrandConfig.navy,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen ?? onSignUp,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.15,
                      child: CustomPaint(painter: _SongketPainter()),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: summary == null
                      ? _GuestContent(onSignUp: onSignUp!)
                      : _MemberContent(summary: summary!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.approval, size: 20, color: BrandConfig.orange),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(AppConfig.passportName,
              style: AppTextStyles.textTheme.titleMedium
                  ?.copyWith(color: BrandConfig.onNavy)),
        ),
      ],
    );
  }
}

class _MemberContent extends StatelessWidget {
  const _MemberContent({required this.summary});

  final PassportSummary summary;

  @override
  Widget build(BuildContext context) {
    final extra = context.tokenExtraColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The points go below the title when they don't fit beside it.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            const _Title(),
            if (summary.points != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: extra.accent,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(context.l10n.passportPoints(summary.points!),
                    style: AppTextStyles.monoMedium
                        .copyWith(color: extra.onAccent)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(builder: (context, constraints) {
          // Three tiles don't fit a small phone or large text.
          final stacked =
              constraints.maxWidth < 290 || context.hasLargeText;
          final stats = [
            if (summary.stamps != null) ...[
              Expanded(
                flex: stacked ? 4 : 3,
                child: _Stat(label: context.l10n.passportStamps, value: '${summary.stamps}'),
              ),
            ],
            if (summary.stamps != null && summary.quizDaysPlayed != null)
              const SizedBox(width: AppSpacing.sm),
            if (summary.quizDaysPlayed != null)
              Expanded(
                flex: 4,
                child: _Stat(
                  label: AppLocalizations.of(context).quizThisWeek,
                  value: '${summary.quizDaysPlayed}/7',
                ),
              ),
          ];
          if (stats.isEmpty) return const _OpenTile();
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: stats),
                const SizedBox(height: AppSpacing.sm),
                const _OpenTile(),
              ],
            );
          }
          return Row(
            children: [
              ...stats,
              const SizedBox(width: AppSpacing.sm),
              const Expanded(flex: 4, child: _OpenTile()),
            ],
          );
        }),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.textTheme;
    return _StatBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              maxLines: context.hasLargeText ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium
                  ?.copyWith(color: AppColors.light.primaryContainer)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                maxLines: 1,
                style: text.titleLarge?.copyWith(
                  color: BrandConfig.onNavy,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
          ),
        ],
      ),
    );
  }
}

class _OpenTile extends StatelessWidget {
  const _OpenTile();

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.textTheme;
    return _StatBox(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.passportCardOpen,
                    style: text.labelMedium
                        ?.copyWith(color: AppColors.light.primaryContainer)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(context.l10n.tabPassport,
                      maxLines: 1,
                      style: text.labelLarge
                          ?.copyWith(color: BrandConfig.onNavy)),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: BrandConfig.orange),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: BrandConfig.onNavy.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: child,
    );
  }
}

class _GuestContent extends StatelessWidget {
  const _GuestContent({required this.onSignUp});

  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Title(),
        const SizedBox(height: AppSpacing.sm),
        Text(
          context.l10n.passportCardGuest(AppConfig.cityFull),
          style: text.bodyMedium
              ?.copyWith(color: AppColors.light.primaryContainer),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: onSignUp,
          style: FilledButton.styleFrom(
            backgroundColor: extra.accent,
            foregroundColor: extra.onAccent,
            minimumSize: const Size(0, AppSpacing.minTouch),
            shape: const StadiumBorder(),
            textStyle: text.labelLarge,
          ),
          child: Text(context.l10n.passportCardSignUp),
        ),
      ],
    );
  }
}

/// The design's songket diamonds: a 28px grid of outlined diamonds.
class _SongketPainter extends CustomPainter {
  const _SongketPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 28.0;
    final paint = Paint()
      ..color = BrandConfig.onNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    for (var y = 0.0; y < size.height; y += cell) {
      for (var x = 0.0; x < size.width; x += cell) {
        final path = Path()
          ..moveTo(x + 14, y + 2)
          ..lineTo(x + 26, y + 14)
          ..lineTo(x + 14, y + 26)
          ..lineTo(x + 2, y + 14)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SongketPainter oldDelegate) => false;
}
