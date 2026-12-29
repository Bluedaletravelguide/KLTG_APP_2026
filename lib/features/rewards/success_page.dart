import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_celebration.dart';
import 'package:kltheguide/features/rewards/my_vouchers_page.dart';
import 'package:kltheguide/features/rewards/widgets/collect_section.dart';
import 'package:kltheguide/features/rewards/widgets/gift_box.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/features/rewards/widgets/voucher_card.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// After redeeming (design: docs/design/rewards/
/// 14c_mystery_voucher_reveal.html): the chosen voucher is printed like a
/// ticket and stamped "RESERVED". Then how to collect it. A tap skips the
/// animation.
class SuccessPage extends StatefulWidget {
  const SuccessPage({
    super.key,
    required this.result,
    required this.office,
  });

  static const routeName = '/passport/rewards/success';

  final RedeemResult result;
  final RewardOffice office;

  /// In place of the page where the voucher was chosen, so that Back leads
  /// to the rewards.
  static Future<void> replace(
    NavigatorState navigator, {
    required RedeemResult result,
    required RewardOffice office,
  }) =>
      navigator.pushReplacement(AppPageRoute<void>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => SuccessPage(result: result, office: office),
      ));

  @override
  State<SuccessPage> createState() => _SuccessPageState();
}

class _SuccessPageState extends State<SuccessPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  // The ticket: printed, then stamped.
  static const _landsAt = 0.8;
  late final Animation<double> _print =
      CurvedAnimation(parent: _controller, curve: const Interval(0.1, 0.6));
  late final Animation<double> _stamp = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.68, _landsAt, curve: Curves.easeIn));

  /// The stamp came down in the animation (not by skipping it).
  bool _landed = false;
  final _scroll = ScrollController();
  bool _started = false;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _controller
      ..addStatusListener((_) => setState(() {}))
      ..addListener(_onTick);
  }

  void _onTick() {
    if (_landed || !_controller.isAnimating || _controller.value < _landsAt) {
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _landed = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_started) return;
    _started = true;
    if (_still) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _replay() {
    _scroll.jumpTo(0);
    _landed = false;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final claim = widget.result.claim;
    final playing = _controller.isAnimating;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: rewardAppBar(context, s.rewardsYourVoucher, actions: [
        if (!_still)
          TextButton(
            onPressed: playing ? null : _replay,
            style: TextButton.styleFrom(
              foregroundColor: c.secondary,
              textStyle: AppTextStyles.textTheme.labelMedium,
            ),
            child: Text(s.rewardsReplay),
          ),
      ]),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.lg,
                AppSpacing.page,
                AppSpacing.section + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Stage(result: widget.result),
                const SizedBox(height: AppSpacing.xl),
                _PrintedTicket(
                  voucher: claim.voucher,
                  printed: _print,
                  stamped: _stamp,
                  celebrate: _landed,
                ),
                const SizedBox(height: AppSpacing.xl),
                CollectSection(claim: claim, office: widget.office),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: () => MyVouchersPage.open(context, replace: true),
                  style: rewardAccentButton(context),
                  child: Text(s.rewardsViewVouchers),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: rewardOutlinedButton(context, height: 48),
                  child: Text(s.rewardsDone),
                ),
              ],
            ),
          ),
          if (playing)
            Positioned.fill(
              child: Semantics(
                button: true,
                label: s.rewardsSkip,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _controller.value = 1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The voucher coming out of a printer's slot; then the
/// "RESERVED" stamp lands on it.
class _PrintedTicket extends StatelessWidget {
  const _PrintedTicket({
    required this.voucher,
    required this.printed,
    required this.stamped,
    required this.celebrate,
  });

  final RewardVoucher voucher;
  final Animation<double> printed;
  final Animation<double> stamped;
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final stamp = ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: FadeTransition(
          opacity: stamped,
          child: ScaleTransition(
            // From its right end, to stay on the ticket.
            alignment: Alignment.centerRight,
            scale: Tween(begin: 1.8, end: 1.0).animate(stamped),
            child: Transform.rotate(
              angle: -0.12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  border: Border.all(color: c.secondary, width: 3),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  AppLocalizations.of(context).rewardsStatusReserved.toUpperCase(),
                  style: AppTextStyles.monoMedium.copyWith(
                    color: c.secondary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: c.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: ClipRect(
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, -1), end: Offset.zero)
                      .animate(printed),
                  child: VoucherCard(voucher: voucher, stamp: stamp),
                ),
              ),
            ),
          ],
        ),
        if (celebrate) const Positioned.fill(child: QuizCelebration()),
      ],
    );
  }
}

/// That it worked, and what it cost.
class _Stage extends StatelessWidget {
  const _Stage({required this.result});

  final RedeemResult result;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final text = AppTextStyles.textTheme;
    final balance = result.balance;
    return GiftCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          const Icon(Icons.confirmation_number,
              size: 48, color: BrandConfig.orange),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.rewardsRedeemed.toUpperCase(),
                    style: text.labelMedium?.copyWith(
                        color: BrandConfig.orange, letterSpacing: 0.6)),
                Text(s.rewardsReserved,
                    style: text.headlineMedium
                        ?.copyWith(color: BrandConfig.onNavy)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  balance == null
                      ? s.rewardsSpent(result.pointsSpent)
                      : s.rewardsSpentBalance(result.pointsSpent, balance),
                  style: text.labelMedium
                      ?.copyWith(color: AppColors.light.primaryContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
