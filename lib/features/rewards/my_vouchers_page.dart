import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/core/widgets/language_reload.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/rewards/my_vouchers_view_model.dart';
import 'package:kltheguide/features/rewards/reward_format.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart';
import 'package:kltheguide/features/rewards/widgets/collect_section.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/features/rewards/widgets/voucher_card.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// The member's redeemed vouchers, newest first (design:
/// docs/design/rewards/14d_my_vouchers.html).
class MyVouchersPage extends StatelessWidget {
  const MyVouchersPage({super.key});

  static const routeName = '/passport/rewards/vouchers';

  /// With [replace], in place of the current page (the reveal screen).
  static Future<void> open(BuildContext context, {bool replace = false}) {
    context.read<AnalyticsService?>()?.logMyVouchersOpen();
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = AppPageRoute<void>(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const MyVouchersPage(),
    );
    return replace ? navigator.pushReplacement(route) : navigator.push(route);
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => MyVouchersViewModel(context.read())..load(),
        child: const _MyVouchersView(),
      );
}

class _MyVouchersView extends StatelessWidget {
  const _MyVouchersView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyVouchersViewModel>();
    final s = AppLocalizations.of(context);
    final vouchers = vm.vouchers;

    final children = <Widget>[
      if (vm.isOffline) ...[
        RewardOfflineNote(s.rewardsVouchersSaved),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (vouchers == null)
        if (vm.status == RewardsStatus.failed)
          RewardMessage(
              icon: Icons.cloud_off,
              text: s.rewardsVouchersFailed,
              onRetry: vm.load)
        else
          for (var i = 0; i < 3; i++) ...const [
            HomeSkeleton(height: 130),
            SizedBox(height: 14),
          ]
      else if (vouchers.claims.isEmpty)
        RewardMessage(icon: Icons.redeem, text: s.rewardsVouchersEmpty)
      else
        for (final claim in vouchers.claims) ...[
          _ClaimCard(claim: claim, office: vouchers.office),
          const SizedBox(height: 14),
        ],
    ];

    return Scaffold(
      backgroundColor: context.tokenColors.surface,
      appBar: rewardAppBar(context, s.rewardsMyVouchers),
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
            children: children,
          ),
        ),
      ),
    );
  }
}

class _ClaimCard extends StatelessWidget {
  const _ClaimCard({required this.claim, required this.office});

  final RewardClaim claim;
  final RewardOffice office;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    final greyed = claim.status == ClaimStatus.expired ||
        claim.status == ClaimStatus.cancelled;
    final reserved = claim.status == ClaimStatus.reserved;

    final (String, Color, Color)? chip = switch (claim.status) {
      ClaimStatus.reserved => (
          s.rewardsStatusReserved,
          c.secondaryContainer,
          c.onSecondaryContainer
        ),
      ClaimStatus.collected => (
          s.rewardsStatusCollected,
          extra.successContainer,
          extra.onSuccessContainer
        ),
      ClaimStatus.expired => (
          s.rewardsStatusExpired,
          c.errorContainer,
          c.onErrorContainer
        ),
      ClaimStatus.cancelled => (
          s.rewardsStatusCancelled,
          c.surfaceContainerHigh,
          c.onSurfaceVariant
        ),
      ClaimStatus.unknown => null,
    };
    final collectBy = claim.collectBy;
    final collectedAt = claim.collectedAt;
    final validUntil = claim.voucher.partnerValidUntil;
    final note = switch (claim.status) {
      ClaimStatus.reserved when collectBy != null =>
        s.rewardsCollectByShort(rewardDate(context, collectBy)),
      ClaimStatus.collected when collectedAt != null =>
        s.rewardsCollectedOn(rewardMoment(context, collectedAt)),
      ClaimStatus.expired when collectBy != null =>
        s.rewardsNotCollected(rewardDate(context, collectBy)),
      ClaimStatus.cancelled => s.rewardsCancelledRefunded,
      _ => null,
    };
    final muted = text.bodyMedium?.copyWith(color: c.onSurfaceVariant);
    final value = claim.voucher.value == null
        ? null
        : Text(claim.voucher.value!,
            style: AppTextStyles.monoMedium.copyWith(
                color: reserved
                    ? c.secondary
                    : greyed
                        ? c.onSurfaceVariant
                        : c.onSurface));

    final card = HomeCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PartnerLogo(url: claim.voucher.partnerLogo, greyed: greyed),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (chip != null && context.hasLargeText) ...[
                      HomeChip(
                          label: chip.$1,
                          background: chip.$2,
                          foreground: chip.$3),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    Text(claim.voucher.partnerName,
                        style: text.labelMedium
                            ?.copyWith(color: c.onSurfaceVariant)),
                    Text(claim.voucher.title,
                        style: text.titleMedium?.copyWith(
                            color: greyed ? c.onSurfaceVariant : c.onSurface)),
                  ],
                ),
              ),
              if (chip != null && !context.hasLargeText) ...[
                const SizedBox(width: AppSpacing.sm),
                HomeChip(
                    label: chip.$1, background: chip.$2, foreground: chip.$3),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (reserved) ...[
            ClaimCodeBox(code: claim.code, trailing: value),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (note != null)
                  Text(note,
                      style: text.labelMedium
                          ?.copyWith(color: c.onSurfaceVariant)),
                FilledButton(
                  onPressed: () => ClaimPage.open(context, claim, office),
                  style: rewardNavyButton(),
                  child: Text(s.rewardsOfficeDetails),
                ),
              ],
            ),
          ] else ...[
            Divider(height: 1, color: c.outlineVariant.withValues(alpha: 0.4)),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(note ?? claim.code, style: muted),
                ),
                if (value != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  value,
                ],
              ],
            ),
          ],
          // The other date: only while the voucher can still be used.
          if (validUntil != null && !greyed) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(s.rewardsPartnerUntil(rewardDate(context, validUntil)),
                style: text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
          ],
        ],
      ),
    );
    return greyed ? Opacity(opacity: 0.75, child: card) : card;
  }
}

/// "Office details" of a reserved voucher: the voucher and how to collect
/// it.
class ClaimPage extends StatelessWidget {
  const ClaimPage({super.key, required this.claim, required this.office});

  static const routeName = '/passport/rewards/voucher';

  final RewardClaim claim;
  final RewardOffice office;

  static Future<void> open(
          BuildContext context, RewardClaim claim, RewardOffice office) =>
      Navigator.of(context).push(AppPageRoute<void>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => ClaimPage(claim: claim, office: office),
      ));

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: context.tokenColors.surface,
        appBar: rewardAppBar(context, AppLocalizations.of(context).rewardsOfficeDetails),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.lg,
              AppSpacing.page,
              AppSpacing.section + MediaQuery.paddingOf(context).bottom),
          children: [
            CollectSection(claim: claim, office: office),
            const SizedBox(height: AppSpacing.xl),
            VoucherCard(voucher: claim.voucher),
          ],
        ),
      );
}
