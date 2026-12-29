import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/rewards/reward_format.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart';
import 'package:kltheguide/features/rewards/widgets/gift_box.dart';
import 'package:kltheguide/features/rewards/widgets/redeem_sheet.dart';
import 'package:kltheguide/features/rewards/widgets/reward_button.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// A live tier (design: docs/design/rewards/14_rewards.html): the big hero
/// when it is the only one, or a compact card in the same style.
class TierCard extends StatelessWidget {
  const TierCard({super.key, required this.reward, required this.isHero});

  final Reward reward;
  final bool isHero;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RewardsViewModel>();
    final s = AppLocalizations.of(context);
    final text = AppTextStyles.textTheme;
    const white = BrandConfig.onNavy;
    final soft = AppColors.light.primaryContainer;
    final cost = reward.pointsCost;
    // Null for guests, or while unknown.
    final has = vm.balance;
    final value = reward.valueLabel;
    final align = isHero ? TextAlign.center : TextAlign.start;

    final ring = GiftRing(
      size: isHero ? 160 : 88,
      progress: has == null || cost <= 0 ? null : (has / cost).clamp(0.0, 1.0),
    );
    final points = Text(
      has == null
          ? s.rewardsPoints(cost)
          : has >= cost
              ? s.rewardsReady
              : s.rewardsRing(has, cost),
      textAlign: align,
      style: AppTextStyles.monoMedium
          .copyWith(color: white, fontSize: isHero ? 16 : null),
    );
    final name = HomeChip(
      label: s.rewardsMysteryVoucher,
      background: white.withValues(alpha: 0.15),
      foreground: white,
    );
    // Without a value, the tier's own name.
    final worth = value == null ? reward.title : s.rewardsWorth(value);
    final title = worth == null
        ? null
        : Semantics(
            header: true,
            child: Text(worth,
                textAlign: align,
                style: (isHero ? text.displayMedium : text.headlineMedium)
                    ?.copyWith(color: white)),
          );

    return GiftCard(
      padding: EdgeInsets.all(isHero ? AppSpacing.xl : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isHero) ...[
            Center(child: ring),
            const SizedBox(height: AppSpacing.md),
            points,
            const SizedBox(height: AppSpacing.lg),
            Center(child: name),
            const SizedBox(height: AppSpacing.xs),
            if (title != null) title,
            const SizedBox(height: AppSpacing.xs),
            Text(s.rewardsInside,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: soft)),
          ] else
            Row(
              children: [
                ring,
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      name,
                      const SizedBox(height: AppSpacing.xs),
                      if (title != null) title,
                      points,
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
          RewardButton(reward: reward),
          const SizedBox(height: AppSpacing.sm),
          if (isHero)
            Text(s.rewardsSmallPrint(AppConfig.appName),
                textAlign: TextAlign.center,
                style: text.labelMedium?.copyWith(color: soft)),
          Center(
            child: TextButton(
              onPressed: () => RewardTermsSheet.show(
                  context, rewardTerms(s, reward, vm.list?.terms)),
              style: TextButton.styleFrom(
                foregroundColor: white,
                minimumSize: const Size(0, AppSpacing.minTouch),
                textStyle: text.labelMedium
                    ?.copyWith(decoration: TextDecoration.underline),
              ),
              child: Text(s.rewardsViewTerms),
            ),
          ),
        ],
      ),
    );
  }
}
