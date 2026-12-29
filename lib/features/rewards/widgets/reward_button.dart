import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/rewards/choose_voucher_page.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// A tier's button: "Redeem now" opens its vouchers; otherwise it says why
/// not yet. For the navy tier card, the same in dark mode.
class RewardButton extends StatelessWidget {
  const RewardButton({super.key, required this.reward});

  final Reward reward;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RewardsViewModel>();
    final s = AppLocalizations.of(context);
    final extra = context.tokenExtraColors;
    final style = rewardAccentButton(context).copyWith(
      // Disabled, it still says something: keep it readable.
      backgroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.disabled)
              ? BrandConfig.onNavy.withValues(alpha: 0.15)
              : extra.accent),
      foregroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.disabled)
              ? AppColors.light.primaryContainer
              : extra.onAccent),
    );
    Widget button(String label, [VoidCallback? onPressed]) => FilledButton(
          onPressed: onPressed,
          style: style,
          child: Text(label, textAlign: TextAlign.center),
        );

    // What can be redeemed is only known from the server's current answer.
    if (vm.isOffline || vm.status == RewardsStatus.failed) {
      return button(s.rewardsGoOnline);
    }
    if (!vm.isFresh) {
      return FilledButton(
        onPressed: null,
        style: style,
        child: const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, color: BrandConfig.onNavy)),
      );
    }
    if (reward.hasItems && !reward.isAvailable) {
      return button(s.rewardsAllClaimed);
    }
    if (!vm.isMember) {
      return button(s.rewardsSignInToRedeem, () => showSignIn(context));
    }
    final needed = reward.pointsNeeded ?? 0;
    if (needed > 0) return button(s.rewardsPointsToGo(needed));
    if (!reward.hasItems) return button(s.rewardsNoItems);
    return button(
        s.rewardsRedeemNow, () => ChooseVoucherPage.open(context, reward));
  }
}
