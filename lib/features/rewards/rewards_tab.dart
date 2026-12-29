import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/quiz/quiz_page.dart';
import 'package:kltheguide/features/rewards/my_vouchers_page.dart';
import 'package:kltheguide/features/rewards/points_history_page.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/features/rewards/widgets/ticket_card.dart';
import 'package:kltheguide/features/rewards/widgets/tier_card.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// The Passport's "Rewards" tab (design:
/// docs/design/rewards/14_rewards.html), under the Passport's header and
/// tabs.
class RewardsTab extends StatefulWidget {
  const RewardsTab({
    super.key,
    required this.onOpenStamps,
    required this.onOpenBadges,
  });

  final VoidCallback onOpenStamps;
  final VoidCallback onOpenBadges;

  @override
  State<RewardsTab> createState() => _RewardsTabState();
}

class _RewardsTabState extends State<RewardsTab> {
  @override
  void initState() {
    super.initState();
    final vm = context.read<RewardsViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(vm.load());
    });
  }

  void _openQuiz(bool isMember) =>
      unawaited(isMember ? QuizPage.open(context) : showSignIn(context));

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RewardsViewModel>();
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final list = vm.list;
    const gap = SizedBox(height: AppSpacing.xl);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.isMember) ...[
          _BalanceCard(balance: vm.balance),
          gap,
        ],
        if (vm.isOffline) ...[
          RewardOfflineNote(s.rewardsSaved),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (list == null)
          vm.status == RewardsStatus.failed
              ? RewardMessage(
                  icon: Icons.cloud_off,
                  text: s.rewardsLoadFailed,
                  onRetry: vm.load)
              : const HomeSkeleton(height: 420)
        else if (list.rewards.isEmpty)
          RewardMessage(icon: Icons.redeem, text: s.rewardsEmpty)
        else
          for (final (i, reward) in list.rewards.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            if (reward.isTeaser)
              TeaserTicket(key: ValueKey(reward.id))
            else
              TierCard(
                key: ValueKey(reward.id),
                reward: reward,
                isHero: list.rewards.length == 1,
              ),
          ],
        gap,
        Semantics(
          header: true,
          child: Text(s.rewardsHowToEarn,
              style: AppTextStyles.sectionTitleSmall
                  .copyWith(color: c.onSurface)),
        ),
        const SizedBox(height: AppSpacing.md),
        _EarnCards(
          onQuiz: () => _openQuiz(vm.isMember),
          onStamps: widget.onOpenStamps,
          onBadges: widget.onOpenBadges,
        ),
      ],
    );
  }
}

/// The design's light card: the member's points, and where they went.
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  /// Null while unknown: then no number at all.
  final int? balance;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final style = rewardNavyButton().copyWith(
      backgroundColor: WidgetStatePropertyAll(c.primaryContainer),
      foregroundColor: WidgetStatePropertyAll(c.onPrimaryContainer),
    );
    final buttons = [
      FilledButton.icon(
        onPressed: () => PointsHistoryPage.open(context),
        style: style,
        icon: const Icon(Icons.history, size: 18),
        label: Text(s.rewardsPointsHistory, textAlign: TextAlign.center),
      ),
      FilledButton.icon(
        onPressed: () => MyVouchersPage.open(context),
        style: style,
        icon: const Icon(Icons.confirmation_number_outlined, size: 18),
        label: Text(s.rewardsMyVouchers, textAlign: TextAlign.center),
      ),
    ];
    return HomeCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: c.secondaryContainer, shape: BoxShape.circle),
                child:
                    Icon(Icons.monetization_on, size: 26, color: c.secondary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.rewardsBalance,
                        style: text.labelMedium
                            ?.copyWith(color: c.onSurfaceVariant)),
                    if (balance != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          s.rewardsPoints(balance!),
                          style: AppTextStyles.monoMedium.copyWith(
                            color: c.onSurface,
                            fontSize: 28,
                            height: 34 / 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.25,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (context.hasLargeText) ...[
            buttons.first,
            const SizedBox(height: AppSpacing.sm),
            buttons.last,
          ] else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: buttons.first),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: buttons.last),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EarnCards extends StatelessWidget {
  const _EarnCards({
    required this.onQuiz,
    required this.onStamps,
    required this.onBadges,
  });

  final VoidCallback onQuiz;
  final VoidCallback onStamps;
  final VoidCallback onBadges;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final cards = [
      _card(context, s.rewardsEarnQuiz, Icons.quiz_outlined,
          c.secondaryContainer, c.onSecondaryContainer, onQuiz),
      _card(
          context,
          s.rewardsEarnStamps(AppConfig.cityShort),
          Icons.approval_outlined,
          c.primaryContainer,
          c.onPrimaryContainer,
          onStamps),
      _card(context, s.rewardsEarnBadges, Icons.workspace_premium_outlined,
          extra.successContainer, extra.onSuccessContainer, onBadges),
    ];
    if (context.hasLargeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, card) in cards.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            card,
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, card) in cards.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: card),
          ],
        ],
      ),
    );
  }

  static Widget _card(BuildContext context, String label, IconData icon,
          Color background, Color foreground, VoidCallback onTap) =>
      HomeCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration:
                  BoxDecoration(color: background, shape: BoxShape.circle),
              child: Icon(icon, size: 20, color: foreground),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(label,
                textAlign: TextAlign.center,
                style: AppTextStyles.textTheme.labelMedium
                    ?.copyWith(color: context.tokenColors.onSurface)),
          ],
        ),
      );
}
