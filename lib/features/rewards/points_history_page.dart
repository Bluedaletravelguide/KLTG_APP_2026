import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/core/widgets/language_reload.dart';
import 'package:kltheguide/data/models/points_entry.dart' show PointsEntry;
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/rewards/points_history_view_model.dart';
import 'package:kltheguide/features/rewards/reward_format.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// Every point earned and spent (`appPointsHistory`), newest first.
class PointsHistoryPage extends StatelessWidget {
  const PointsHistoryPage({super.key});

  static const routeName = '/passport/rewards/points';

  static Future<void> open(BuildContext context) {
    context.read<AnalyticsService?>()?.logPointsHistoryOpen();
    return Navigator.of(context, rootNavigator: true).push(AppPageRoute<void>(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const PointsHistoryPage(),
    ));
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => PointsHistoryViewModel(
          rewards: context.read(),
          points: context.read(),
        )..load(),
        child: const _PointsHistoryView(),
      );
}

class _PointsHistoryView extends StatelessWidget {
  const _PointsHistoryView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PointsHistoryViewModel>();
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final entries = vm.entries;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: rewardAppBar(context, s.rewardsPointsHistory),
      body: LanguageReload(
        onChanged: vm.load,
        child: RefreshIndicator(
          onRefresh: vm.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.lg,
                AppSpacing.page,
                AppSpacing.section + MediaQuery.paddingOf(context).bottom),
            children: [
              if (vm.isOffline) ...[
                RewardOfflineNote(s.rewardsHistorySaved),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (vm.balance != null) ...[
                Text('${s.rewardsBalance}: ${s.rewardsPoints(vm.balance!)}',
                    style: text.titleMedium?.copyWith(color: c.onSurface)),
                const SizedBox(height: AppSpacing.md),
              ],
              if (entries == null && !vm.hasFailed)
                for (var i = 0; i < 5; i++) ...const [
                  HomeSkeleton(height: 60),
                  SizedBox(height: AppSpacing.sm),
                ]
              else if (entries != null && entries.isEmpty && !vm.hasFailed)
                RewardMessage(icon: Icons.toll, text: s.rewardsHistoryEmpty)
              else
                for (final entry in entries ?? const <PointsEntry>[]) ...[
                  _EntryRow(entry: entry),
                  const SizedBox(height: AppSpacing.sm),
                ],
              if (vm.hasFailed)
                RewardMessage(
                  icon: Icons.cloud_off,
                  text: s.rewardsHistoryFailed,
                  onRetry: vm.retry,
                )
              else if (vm.hasMore)
                TextButton(
                  onPressed: vm.isLoading ? null : vm.loadMore,
                  style: TextButton.styleFrom(
                    foregroundColor: c.primary,
                    minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                    textStyle: text.labelLarge,
                  ),
                  child: vm.isLoading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text(s.rewardsHistoryMore),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final PointsEntry entry;

  static String _label(AppLocalizations s, String source) => switch (source) {
        'quiz' => s.rewardsSourceQuiz,
        'quiz_streak_bonus' => s.rewardsSourceQuizBonus,
        'stamp' => s.rewardsSourceStamp(AppConfig.cityShort),
        'stamp_all_bonus' => s.rewardsSourceStampBonus,
        'partner_badge' => s.rewardsSourceBadge,
        'reward_redeem' => s.rewardsSourceRedeem,
        'reward_refund' => s.rewardsSourceRefund,
        _ => s.rewardsSourceOther,
      };

  static IconData _icon(String source) => switch (source) {
        'quiz' => Icons.quiz_outlined,
        'quiz_streak_bonus' => Icons.local_fire_department_outlined,
        'stamp' => Icons.approval_outlined,
        'stamp_all_bonus' => Icons.emoji_events_outlined,
        'partner_badge' => Icons.workspace_premium_outlined,
        'reward_redeem' => Icons.redeem,
        'reward_refund' => Icons.undo,
        _ => Icons.toll_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final at = entry.createdAt;
    final gained = entry.amount >= 0;
    return HomeCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: gained ? c.secondaryContainer : c.primaryContainer,
                shape: BoxShape.circle),
            child: Icon(_icon(entry.source),
                size: 20,
                color: gained ? c.onSecondaryContainer : c.onPrimaryContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_label(s, entry.source),
                    style: text.labelLarge?.copyWith(color: c.onSurface)),
                if (at != null)
                  Text(rewardMoment(context, at),
                      style:
                          text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            '${gained ? '+' : '−'}${s.rewardsPoints(entry.amount.abs())}',
            style: AppTextStyles.monoMedium.copyWith(
                color: gained
                    ? context.tokenExtraColors.success
                    : c.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
