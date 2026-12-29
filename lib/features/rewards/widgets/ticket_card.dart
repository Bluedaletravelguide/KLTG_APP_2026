import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/widgets/partner_badge.dart'
    show partnerCategoryIcon;
import 'package:kltheguide/features/rewards/widgets/gift_box.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/l10n/category_names.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// One voucher the member can choose, as a ticket (design:
/// docs/design/rewards/14b_rewards_after_reveal.html). A tap opens its
/// details.
class VoucherTicket extends StatelessWidget {
  const VoucherTicket({
    super.key,
    required this.item,
    required this.onTap,
    required this.onChoose,
  });

  final RewardItem item;
  final VoidCallback onTap;

  /// Null while it can't be chosen.
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final voucher = item.voucher;
    final value = voucher.value;
    final partner = [
      voucher.partnerName,
      if (voucher.category != null) categoryName(s, voucher.category!),
    ].where((line) => line.isNotEmpty).join(' · ');
    return _Ticket(
      onTap: onTap,
      panelColor: BrandConfig.navy,
      panel: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (voucher.partnerLogo != null)
            PartnerLogo(url: voucher.partnerLogo, size: 48)
          else
            Icon(partnerCategoryIcon(voucher.category),
                size: 26, color: BrandConfig.orange),
          if (value != null) ...[
            const SizedBox(height: AppSpacing.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: AppTextStyles.monoMedium
                      .copyWith(color: BrandConfig.onNavy)),
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (partner.isNotEmpty)
            Text(partner,
                style: text.labelMedium?.copyWith(color: c.secondary)),
          Text(voucher.title,
              style: text.titleMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: item.left == 0 ? null : onChoose,
                style: rewardAccentButton(context).copyWith(
                  minimumSize: const WidgetStatePropertyAll(
                      Size(0, AppSpacing.minTouch)),
                  padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: AppSpacing.lg)),
                ),
                child:
                    Text(item.left == 0 ? s.rewardsSoldOut : s.rewardsChoose),
              ),
              OnlyLeftTag(item: item),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Only 3 left"; nothing when there are more, or when it isn't known.
class OnlyLeftTag extends StatelessWidget {
  const OnlyLeftTag({
    super.key,
    required this.item,
    this.padding = EdgeInsets.zero,
  });

  static const _few = 5;

  final RewardItem item;

  /// Only there with the tag.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final left = item.left ?? 0;
    if (left < 1 || left > _few) return const SizedBox.shrink();
    final c = context.tokenColors;
    return Padding(
      padding: padding,
      child: HomeChip(
        label: AppLocalizations.of(context).rewardsOnlyLeft(left),
        background: c.secondaryContainer,
        foreground: c.onSecondaryContainer,
      ),
    );
  }
}

/// A tier that is only announced: no cost, value or button.
class TeaserTicket extends StatelessWidget {
  const TeaserTicket({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    return _Ticket(
      panelColor: c.primaryContainer.withValues(alpha: 0.45),
      panel: const GiftArt(size: 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HomeChip(
                    label: s.rewardsRevealingSoon,
                    background: c.secondaryContainer,
                    foreground: c.onSecondaryContainer,
                  ),
                ),
              ),
              Icon(Icons.auto_awesome,
                  size: 18, color: context.tokenExtraColors.accent),
            ],
          ),
          const SizedBox(height: 6),
          Text(s.rewardsTeaser,
              style: AppTextStyles.textTheme.titleMedium
                  ?.copyWith(color: c.onSurface)),
        ],
      ),
    );
  }
}

/// The ticket's shape: a coloured stub, a dashed tear line with a notch at
/// each end, and the rest.
class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.panel,
    required this.panelColor,
    required this.child,
    this.onTap,
  });

  static const double _stub = 96;

  final Widget panel;
  final Color panelColor;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return HomeCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter:
            _TearLine(at: _stub, line: c.outlineVariant, notch: c.surface),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: _stub,
                padding: const EdgeInsets.all(AppSpacing.md),
                color: panelColor,
                alignment: Alignment.center,
                child: panel,
              ),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 96),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TearLine extends CustomPainter {
  const _TearLine({required this.at, required this.line, required this.notch});

  final double at;
  final Color line;
  final Color notch;

  @override
  void paint(Canvas canvas, Size size) {
    final dash = Paint()
      ..color = line
      ..strokeWidth = 2;
    for (var y = 12.0; y < size.height - 10; y += 8) {
      canvas.drawLine(Offset(at, y), Offset(at, y + 4), dash);
    }
    final hole = Paint()..color = notch;
    canvas
      ..drawCircle(Offset(at, 0), 8, hole)
      ..drawCircle(Offset(at, size.height), 8, hole);
  }

  @override
  bool shouldRepaint(_TearLine old) =>
      old.at != at || old.line != line || old.notch != notch;
}
