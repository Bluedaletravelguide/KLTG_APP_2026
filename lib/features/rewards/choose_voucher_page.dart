import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/core/widgets/language_reload.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/rewards/choose_voucher_view_model.dart';
import 'package:kltheguide/features/rewards/my_vouchers_page.dart';
import 'package:kltheguide/features/rewards/reward_format.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart';
import 'package:kltheguide/features/rewards/success_page.dart';
import 'package:kltheguide/features/rewards/widgets/redeem_sheet.dart';
import 'package:kltheguide/features/rewards/widgets/reward_button.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/features/rewards/widgets/ticket_card.dart';
import 'package:kltheguide/features/rewards/widgets/voucher_card.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// "Choose your RM100 voucher": the vouchers inside a tier, as the ticket
/// cards of docs/design/rewards/14b_rewards_after_reveal.html.
class ChooseVoucherPage extends StatefulWidget {
  const ChooseVoucherPage._(this.reward);

  static const routeName = '/passport/rewards/choose';

  final Reward reward;

  static Future<void> open(BuildContext context, Reward reward) {
    final vm = context.read<RewardsViewModel>()..logTierOpen(reward);
    return Navigator.of(context, rootNavigator: true).push(AppPageRoute<void>(
      settings: const RouteSettings(name: routeName),
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: vm),
          ChangeNotifierProvider(
              create: (c) =>
                  ChooseVoucherViewModel(c.read(), rewardId: reward.id)
                    ..load()),
        ],
        child: ChooseVoucherPage._(reward),
      ),
    ));
  }

  @override
  State<ChooseVoucherPage> createState() => _ChooseVoucherPageState();
}

class _ChooseVoucherPageState extends State<ChooseVoucherPage> {
  late final RewardsViewModel _rewards = context.read<RewardsViewModel>();
  late final ChooseVoucherViewModel _items =
      context.read<ChooseVoucherViewModel>();
  late bool _wasMember = _rewards.isMember;

  @override
  void initState() {
    super.initState();
    _rewards.addListener(_onSession);
  }

  @override
  void dispose() {
    _rewards.removeListener(_onSession);
    super.dispose();
  }

  /// Signed in again on this page.
  void _onSession() {
    final isMember = _rewards.isMember;
    if (isMember && !_wasMember) unawaited(_items.load());
    _wasMember = isMember;
  }

  Future<void> _view(RewardItem item, Reward reward) async {
    _rewards.logItemView(reward, item);
    final chosen = await _VoucherSheet.show(context, item,
        rewardTerms(AppLocalizations.of(context), reward, _rewards.list?.terms));
    if (chosen && mounted) await _choose(item, reward);
  }

  Future<void> _choose(RewardItem item, Reward reward) async {
    // Taken before waiting: a redeemed voucher must always be shown.
    final navigator = Navigator.of(context, rootNavigator: true);
    final result = await RedeemSheet.show(context,
        reward: reward,
        item: item,
        points: _items.items?.pointsCost ?? reward.pointsCost);
    if (!navigator.mounted) return;
    if (result != null) {
      await SuccessPage.replace(navigator,
          result: result,
          office: _rewards.list?.office ?? const RewardOffice());
    } else if (_rewards.failure != null && mounted) {
      // It may have run out: show what is left.
      unawaited(_items.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RewardsViewModel>();
    final items = context.watch<ChooseVoucherViewModel>();
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    // The list may have been reloaded since.
    final reward = vm.current(widget.reward) ?? widget.reward;
    final value = reward.valueLabel;
    final balance = vm.balance;
    final cost = items.items?.pointsCost ?? reward.pointsCost;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: rewardAppBar(context, s.rewardsTitle),
      body: LanguageReload(
        onChanged: items.load,
        child: RefreshIndicator(
          onRefresh: items.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg,
                AppSpacing.page, AppSpacing.section),
            children: [
              Semantics(
                header: true,
                child: Text(
                    value == null
                        ? s.rewardsChooseTitlePlain
                        : s.rewardsChooseTitle(value),
                    style: text.headlineMedium?.copyWith(color: c.onSurface)),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (balance != null)
                    HomeChip(
                      label: '${s.rewardsBalance}: ${s.rewardsPoints(balance)}',
                      background: c.primaryContainer,
                      foreground: c.onPrimaryContainer,
                    ),
                  HomeChip(
                    label: s.rewardsWillUse(cost),
                    background: c.secondaryContainer,
                    foreground: c.onSecondaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              if (vm.unanswered case final item?) ...[
                _UnansweredNote(
                    voucher: item.voucher.title, onOpen: vm.dismissUnanswered),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (!vm.isMember)
                RewardButton(reward: reward)
              else
                ..._content(s, items, reward, isBusy: vm.isRedeeming),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations s, ChooseVoucherViewModel items, Reward reward,
      {required bool isBusy}) {
    final list = items.items?.items ?? const [];
    return switch (items.status) {
      ChooseVoucherStatus.loading => const [HomeSkeleton(height: 320)],
      ChooseVoucherStatus.failed => [
          RewardMessage(
              icon: Icons.cloud_off,
              text: s.rewardsItemsFailed,
              onRetry: items.load)
        ],
      ChooseVoucherStatus.refused => [
          RewardMessage(icon: Icons.redeem, text: items.message)
        ],
      ChooseVoucherStatus.ready when list.isEmpty => [
          RewardMessage(
              icon: Icons.redeem,
              text: items.message.isEmpty ? s.rewardsNoItems : items.message)
        ],
      ChooseVoucherStatus.ready => [
          for (final (i, item) in list.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            VoucherTicket(
              key: ValueKey(item.id),
              item: item,
              onTap: () => _view(item, reward),
              onChoose: isBusy ? null : () => _choose(item, reward),
            ),
          ],
        ],
    };
  }
}

/// The last redeem got no answer, so it may have worked.
class _UnansweredNote extends StatelessWidget {
  const _UnansweredNote({required this.voucher, required this.onOpen});

  final String voucher;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.rewardsUnanswered(voucher),
              style: AppTextStyles.textTheme.bodyMedium
                  ?.copyWith(color: c.onSecondaryContainer)),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () {
              onOpen();
              MyVouchersPage.open(context);
            },
            style: rewardNavyButton(),
            child: Text(s.rewardsMyVouchers),
          ),
        ],
      ),
    );
  }
}

/// A voucher's details, before choosing it. Closes with true for "Choose".
class _VoucherSheet extends StatelessWidget {
  const _VoucherSheet(this.item, this.terms);

  final RewardItem item;
  final String terms;

  static Future<bool> show(
          BuildContext context, RewardItem item, String terms) async =>
      await showModalBottomSheet<bool>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: context.tokenColors.surface,
        shape: rewardSheetShape,
        builder: (_) => _VoucherSheet(item, terms),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, 0, AppSpacing.page, AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VoucherCard(voucher: item.voucher),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OnlyLeftTag(
                      item: item,
                      padding: const EdgeInsets.only(top: AppSpacing.lg)),
                ),
                const SizedBox(height: AppSpacing.xl),
                Semantics(
                  header: true,
                  child: Text(s.rewardsTermsTitle,
                      style: text.titleMedium?.copyWith(color: c.onSurface)),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(terms,
                    style:
                        text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.page, vertical: AppSpacing.md),
            child: FilledButton(
              onPressed:
                  item.left == 0 ? null : () => Navigator.of(context).pop(true),
              style: rewardAccentButton(context),
              child: Text(item.left == 0 ? s.rewardsSoldOut : s.rewardsChoose),
            ),
          ),
        ),
      ],
    );
  }
}
