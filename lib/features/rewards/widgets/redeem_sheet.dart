import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/rewards/reward_format.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// The T&C, from the confirm sheet.
class RewardTermsSheet extends StatelessWidget {
  const RewardTermsSheet._(this.terms);

  final String terms;

  static Future<void> show(BuildContext context, String terms) =>
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: homeCardColor(context.tokenColors),
        shape: rewardSheetShape,
        builder: (_) => RewardTermsSheet._(terms),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.section, 0, AppSpacing.section, AppSpacing.section),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(s.rewardsTermsTitle,
                style: text.titleLarge?.copyWith(color: c.onSurface)),
          ),
          const SizedBox(height: AppSpacing.md),
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                terms,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: rewardNavyButton(),
            child: Text(s.rewardsGotIt),
          ),
        ],
      ),
    );
  }
}

/// "Use 200 pts for RM10 Off Coffee at Partner?" with the required T&C
/// checkbox. Closes itself with the voucher, and can't be closed while the
/// server is deciding.
class RedeemSheet extends StatefulWidget {
  const RedeemSheet._(this.reward, this.item, this.points);

  final Reward reward;
  final RewardItem item;

  /// What it costs.
  final int points;

  static Future<RedeemResult?> show(
    BuildContext context, {
    required Reward reward,
    required RewardItem item,
    required int points,
  }) {
    final vm = context.read<RewardsViewModel>()
      ..startRedeem(reward, item, points: points);
    return showModalBottomSheet<RedeemResult>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      // Dragging would close it even while waiting.
      enableDrag: false,
      backgroundColor: homeCardColor(context.tokenColors),
      shape: rewardSheetShape,
      builder: (_) => ChangeNotifierProvider.value(
        value: vm,
        child: RedeemSheet._(reward, item, points),
      ),
    );
  }

  @override
  State<RedeemSheet> createState() => _RedeemSheetState();
}

class _RedeemSheetState extends State<RedeemSheet> {
  late final RewardsViewModel _vm = context.read<RewardsViewModel>();
  bool _agreed = false;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_closeIfSignedOut);
  }

  @override
  void dispose() {
    _vm.removeListener(_closeIfSignedOut);
    super.dispose();
  }

  void _close([RedeemResult? result]) {
    if (_closed || !mounted) return;
    _closed = true;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    // The T&C may be open on top.
    navigator.popUntil((r) => r == route);
    navigator.pop(result);
  }

  /// The session ended under the sheet.
  void _closeIfSignedOut() {
    if (!_vm.isMember) _close();
  }

  Future<void> _redeem() async {
    final result = await _vm.redeem(widget.reward, widget.item);
    if (result != null) _close(result);
  }

  String _failureText(AppLocalizations s, RedeemFailure failure) => switch (failure.problem) {
        RedeemProblem.notEnoughPoints => failure.pointsNeeded == null
            ? s.rewardsNotEnoughPlain
            : s.rewardsNotEnough(failure.pointsNeeded!),
        RedeemProblem.soldOut => s.rewardsJustSoldOut,
        RedeemProblem.termsNotAgreed => s.rewardsTermsNeeded,
        RedeemProblem.unavailable => s.rewardsUnavailable,
        RedeemProblem.noAnswer => s.rewardsNoAnswer,
        RedeemProblem.other =>
          failure.message.isEmpty ? s.rewardsRedeemFailed : failure.message,
      };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RewardsViewModel>();
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    final reward = widget.reward;
    final voucher = widget.item.voucher;
    final failure = vm.failure;
    final waiting = vm.isRedeeming;
    final canSend = _agreed && !waiting && (failure?.canRetry ?? true);

    return PopScope(
      canPop: !waiting,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                voucher.partnerName.isEmpty
                    ? s.rewardsConfirmTitle(voucher.title, widget.points)
                    : s.rewardsConfirmUse(
                        widget.points, voucher.title, voucher.partnerName),
                style: text.headlineMedium?.copyWith(color: c.onSurface),
              ),
            ),
            const SizedBox(height: 6),
            Text(s.rewardsConfirmBody,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.lg),
            Material(
              color: c.brightness == Brightness.dark
                  ? c.surfaceContainer
                  : c.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              clipBehavior: Clip.antiAlias,
              child: CheckboxListTile(
                value: _agreed,
                onChanged: waiting
                    ? null
                    : (value) => setState(() => _agreed = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: c.primary,
                checkColor: c.onPrimary,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                title: Text(s.rewardsAgree,
                    style: text.bodyMedium?.copyWith(color: c.onSurface)),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => RewardTermsSheet.show(
                    context, rewardTerms(s, reward, vm.list?.terms)),
                style: TextButton.styleFrom(
                  foregroundColor: c.primary,
                  minimumSize: const Size(0, AppSpacing.minTouch),
                  textStyle: text.labelLarge
                      ?.copyWith(decoration: TextDecoration.underline),
                ),
                child: Text(s.rewardsViewTerms),
              ),
            ),
            if (failure != null && !waiting) ...[
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: c.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(_failureText(s, failure),
                      style:
                          text.bodyMedium?.copyWith(color: c.onErrorContainer)),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: waiting ? null : _close,
                    style: rewardOutlinedButton(context, height: 48),
                    child: Text(s.rewardsCancel),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    // Off while waiting, so it can't be sent twice.
                    onPressed: canSend ? _redeem : null,
                    style: rewardAccentButton(context).copyWith(
                        minimumSize: const WidgetStatePropertyAll(Size(0, 48))),
                    child: waiting
                        ? SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: extra.accent),
                          )
                        : Text(failure?.canRetry ?? false
                            ? s.exploreRetry
                            : s.rewardsRedeem),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
