import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/core/widgets/language_reload.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/passport_view_model.dart';
import 'package:kltheguide/features/passport/points_view_model.dart';
import 'package:kltheguide/features/passport/widgets/check_in_sheet.dart';
import 'package:kltheguide/features/passport/widgets/inked_dialog.dart';
import 'package:kltheguide/features/passport/widgets/nearby_card.dart';
import 'package:kltheguide/features/passport/stamp_count_view_model.dart';
import 'package:kltheguide/features/passport/widgets/passport_header.dart';
import 'package:kltheguide/features/passport/widgets/passport_panel.dart';
import 'package:kltheguide/features/passport/widgets/passport_tabs.dart';
import 'package:kltheguide/features/passport/widgets/partner_badge.dart';
import 'package:kltheguide/features/passport/widgets/partner_card.dart';
import 'package:kltheguide/features/passport/widgets/stamp_card.dart';
import 'package:kltheguide/features/rewards/rewards_tab.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/features/shell/widgets/travel_buddy_fab.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// The Passport tab (design: docs/design/passport/11_kl_passport.html):
/// landmark stamps and partner badges, collected by checking in on site,
/// and the rewards their points can buy.
/// The places come from the server only (`appStampPlaces`,
/// `appPartnerBadges`), not from the
/// Maps tab's landmarks.
class PassportPage extends StatelessWidget {
  const PassportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: _createPassport),
        // Lazy: created when the Rewards tab is first opened.
        ChangeNotifierProvider(
          create: (context) => RewardsViewModel(
            repository: context.read(),
            auth: context.read(),
            points: context.read(),
            analytics: context.read<AnalyticsService?>(),
          ),
        ),
      ],
      child: const _PassportView(),
    );
  }

  static PassportViewModel _createPassport(BuildContext context) {
    final points = context.read<PointsViewModel>();
    final count = context.read<StampCountViewModel>();
    return PassportViewModel(
      repository: context.read(),
      location: context.read(),
      auth: context.read(),
      analytics: context.read<AnalyticsService?>(),
      onPointsChanged: (balance) => points.refresh(known: balance),
      onCollectedChanged: count.update,
    );
  }
}

class _PassportView extends StatefulWidget {
  const _PassportView();

  @override
  State<_PassportView> createState() => _PassportViewState();
}

class _PassportViewState extends State<_PassportView>
    with SingleTickerProviderStateMixin {
  late final PassportViewModel _vm = context.read<PassportViewModel>();
  late final AppLifecycleListener _lifecycle;
  late final AnimationController _drop =
      AnimationController(vsync: this, duration: StampDrop.duration);
  final Map<int, GlobalKey> _cardKeys = {};
  final ScrollController _scroll = ScrollController();

  /// While a new stamp is being shown.
  bool _celebrating = false;

  /// The place whose stamp is coming down, or whose badge is popping up.
  int? _droppingId;
  bool _landed = false;
  double _landing = StampDrop.landing;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_celebrate);
    _drop.addListener(_onDrop);
    _lifecycle = AppLifecycleListener(
        onShow: () {
          _vm.onAppShown();
          if (_vm.isActive) _reloadRewards();
        },
        onHide: _vm.onAppHidden);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The tab is kept alive when hidden: the location may only be read
    // while it is showing.
    final active = (Provider.of<ShellViewModel?>(context)?.currentTab ??
            ShellTab.passport) ==
        ShellTab.passport;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || active == _vm.isActive) return;
      _vm.setActive(active);
      if (active) {
        context.read<PointsViewModel>().refresh();
        _reloadRewards();
      }
    });
  }

  @override
  void dispose() {
    _vm.removeListener(_celebrate);
    _lifecycle.dispose();
    _drop.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------- Sections

  /// The rewards may have sold out, or gone live, meanwhile.
  void _reloadRewards() {
    if (_vm.section == PassportSection.rewards) {
      context.read<RewardsViewModel>().reloadIfOpened();
    }
  }

  /// Opens another tab from inside one, from the top.
  void _openSection(PassportSection section) {
    _vm.selectSection(section);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  // ----------------------------------------------------------- Celebration

  void _onDrop() {
    if (_landed || _drop.value < _landing) return;
    _landed = true;
    StampDrop.haptic();
  }

  /// Shows a new stamp or badge: opens its tab, scrolls to its card, drops
  /// the stamp on it (or pops the badge up), then the points. A tap skips the drop. Waits until the tab is showing.
  Future<void> _celebrate() async {
    final result = _vm.celebration;
    if (result == null || _celebrating || !_vm.isActive) return;
    final place = _vm.placeById(result.placeId);
    if (place == null) return;
    _celebrating = true;
    _vm.reveal(place);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    final still = MediaQuery.disableAnimationsOf(context);
    final card = _cardKeys[place.id]?.currentContext;
    if (card != null && card.mounted) {
      await Scrollable.ensureVisible(
        card,
        alignment: 0.5,
        duration: still ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      if (!mounted) return;
    }
    if (still) {
      StampDrop.haptic();
    } else {
      _landed = false;
      final badge = place is PartnerPlace;
      _drop.duration = badge ? BadgePop.duration : StampDrop.duration;
      _landing = badge ? BadgePop.landing : StampDrop.landing;
      setState(() => _droppingId = place.id);
      _drop.value = 0;
      await _drop.forward().orCancel.catchError((_) {});
      if (!mounted) return;
      setState(() => _droppingId = null);
    }

    // Signed out meanwhile: nothing left to show.
    final current = identical(_vm.celebration, result);
    if (current) _vm.endCelebration();
    if (current) {
      await showDialog<void>(
        context: context,
        builder: (_) => switch (place) {
          StampPlace() => InkedDialog(place: place, result: result),
          PartnerPlace() => BadgeEarnedDialog(
              place: place,
              color: partnerColor(place, _vm.partners?.categories ?? const []),
              result: result),
        },
      );
    }
    _celebrating = false;
    if (mounted) unawaited(_celebrate()); // Another one meanwhile.
  }

  void _skipDrop() => _drop.value = 1;

  // ----------------------------------------------------------------- Build

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PassportViewModel>();
    final c = context.tokenColors;
    final statusBar = MediaQuery.paddingOf(context).top;

    final page = Stack(
      fit: StackFit.expand, // Short pages too.
      children: [
        RefreshIndicator(
          edgeOffset: statusBar,
          onRefresh: () => Future.wait([
            vm.refresh(),
            context.read<PointsViewModel>().refresh(),
            if (vm.section == PassportSection.rewards)
              context.read<RewardsViewModel>().load(),
          ]),
          child: SingleChildScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PassportHeader(
                  isMember: vm.isMember,
                  name: vm.memberName,
                  points: context.watch<PointsViewModel>().balance,
                  passport: vm.passport,
                ),
                Padding(
                  // Clear of the dock and the Travel Buddy button.
                  padding: EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.lg,
                      AppSpacing.page,
                      TravelBuddyFab.clearance +
                          MediaQuery.paddingOf(context).bottom),
                  child: _content(context, vm),
                ),
              ],
            ),
          ),
        ),
        // Keeps the status bar readable when the header scrolls away.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: statusBar,
          child: const ColoredBox(color: BrandConfig.navy),
        ),
        if (_droppingId != null)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _skipDrop,
              child: ColoredBox(color: c.scrim.withValues(alpha: 0)),
            ),
          ),
      ],
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // over the navy header
      child: LanguageReload(
        onChanged: () {
          if (!_vm.isActive) return; // Loads when the tab becomes active.
          _vm.load();
          _reloadRewards();
        },
        child: ColoredBox(color: c.surface, child: page),
      ),
    );
  }

  Widget _content(BuildContext context, PassportViewModel vm) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final badges = vm.section == PassportSection.badges;
    final rewards = vm.section == PassportSection.rewards;
    const gap = SizedBox(height: AppSpacing.lg);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.isSaved) ...[
          Row(
            children: [
              Icon(Icons.cloud_off, size: 18, color: c.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  !vm.isMember
                      ? s.passportSavedGuest
                      : badges
                          ? s.passportBadgesSaved
                          : s.passportSaved,
                  style: AppTextStyles.textTheme.bodyMedium
                      ?.copyWith(color: c.onSurfaceVariant),
                ),
              ),
            ],
          ),
          gap,
        ],
        if (rewards) ...[
          // Its own banners are below the tabs.
        ] else if (!vm.isMember) ...[
          _GuestBanner(
            text: badges ? s.passportBadgesGuestBanner : s.passportGuestBanner,
            onSignIn: () => showSignIn(context),
          ),
          gap,
        ] else if (vm.hasPlacesLeft &&
            vm.nearbyStatus != NearbyStatus.idle) ...[
          NearbyCard(vm: vm, onCheckIn: vm.checkIn),
          gap,
        ],
        PassportTabs(selected: vm.section, onSelected: vm.selectSection),
        gap,
        ...switch (vm.section) {
          PassportSection.stamps => _stamps(context, vm),
          PassportSection.badges => _badges(context, vm),
          PassportSection.rewards => [
              RewardsTab(
                onOpenStamps: () => _openSection(PassportSection.stamps),
                onOpenBadges: () => _openSection(PassportSection.badges),
              ),
            ],
        },
        // Never in profile or release builds. Stays last.
        if (kDebugMode && vm.isMember)
          SwitchListTile(
            value: vm.debugBypassMock,
            onChanged: vm.setDebugBypassMock,
            title: const Text('Debug: allow mock location'),
          ),
      ],
    );
  }

  List<Widget> _stamps(BuildContext context, PassportViewModel vm) {
    final s = AppLocalizations.of(context);
    final passport = vm.passport;
    if (passport == null) {
      return [_missing(vm.status, s.passportLoadFailed, vm.load)];
    }
    // The last stamp's card waits for its stamp to land.
    final complete =
        vm.isMember && passport.isComplete && vm.celebration == null;
    return [
      if (complete) ...[
        _CompleteCard(
          passport: passport,
          onRewards: () => _openSection(PassportSection.rewards),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (passport.places.isEmpty)
        _Message(icon: Icons.approval_outlined, text: s.passportEmpty)
      else
        ..._grid(context, [
          for (final place in passport.places)
            StampCard(
              key: _cardKeys.putIfAbsent(place.id, GlobalKey.new),
              place: place,
              waitsForInk: vm.celebration?.placeId == place.id,
              drop: _droppingId == place.id ? _drop : null,
              onTap: () => CheckInSheet.show(context, place),
            ),
        ]),
    ];
  }

  List<Widget> _badges(BuildContext context, PassportViewModel vm) {
    final s = AppLocalizations.of(context);
    final partners = vm.partners;
    if (partners == null) {
      return [_missing(vm.partnerStatus, s.passportBadgesLoadFailed, vm.load)];
    }
    if (partners.places.isEmpty) {
      return [
        _Message(icon: Icons.storefront_outlined, text: s.passportBadgesEmpty)
      ];
    }
    return [
      if (partners.collected != null) ...[
        BadgesStrip(collected: partners.collected!, total: partners.total),
        const SizedBox(height: AppSpacing.md),
      ],
      if (partners.categories.isNotEmpty) ...[
        BadgeCategoryChips(
          categories: partners.categories,
          selected: vm.category,
          onSelected: vm.selectCategory,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      ..._grid(context, [
        for (final place in vm.shownPartners)
          PartnerCard(
            key: _cardKeys.putIfAbsent(place.id, GlobalKey.new),
            place: place,
            color: partnerColor(place, partners.categories),
            waitsForPop: vm.celebration?.placeId == place.id,
            pop: _droppingId == place.id ? _drop : null,
            onTap: () => CheckInSheet.show(context, place),
          ),
      ]),
    ];
  }

  Widget _missing(PassportStatus status, String text, VoidCallback onRetry) =>
      status == PassportStatus.failed
          ? _Message(icon: Icons.cloud_off, text: text, onRetry: onRetry)
          : const _Loading();

  /// Two cards a row; one with very large text.
  List<Widget> _grid(BuildContext context, List<Widget> cards) {
    final columns = context.hasHugeText ? 1 : 2;
    return [
      for (var i = 0; i < cards.length; i += columns) ...[
        if (i > 0) const SizedBox(height: AppSpacing.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[i]),
              if (columns == 2) ...[
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: i + 1 < cards.length
                      ? cards[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ];
  }
}

class _GuestBanner extends StatelessWidget {
  const _GuestBanner({required this.text, required this.onSignIn});

  final String text;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final extra = context.tokenExtraColors;
    final style = AppTextStyles.textTheme;
    return PassportPanel(
      icon: Icons.approval_outlined,
      highlighted: true,
      trailing: FilledButton(
        onPressed: onSignIn,
        style: FilledButton.styleFrom(
          backgroundColor: extra.accent,
          foregroundColor: extra.onAccent,
          minimumSize: const Size(0, AppSpacing.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: const StadiumBorder(),
          elevation: 1,
          textStyle: style.labelMedium,
        ),
        child: Text(s.authSignIn),
      ),
      child: Text(text,
          style: style.titleMedium
              ?.copyWith(color: context.tokenColors.onSurface)),
    );
  }
}

/// Every stamp collected, with the way to the rewards.
class _CompleteCard extends StatelessWidget {
  const _CompleteCard({required this.passport, required this.onRewards});

  final StampPassport passport;
  final VoidCallback onRewards;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: extra.successContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        children: [
          Icon(Icons.emoji_events, size: 32, color: extra.onSuccessContainer),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.passportCompleteTitle(
                      passport.total, AppConfig.cityShort),
                  style: text.titleMedium
                      ?.copyWith(color: extra.onSuccessContainer),
                ),
                if (passport.isBonusAwarded && passport.bonusPoints > 0)
                  Text(
                    s.passportCompleteBonus(passport.bonusPoints),
                    style: text.bodyMedium
                        ?.copyWith(color: extra.onSuccessContainer),
                  ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: onRewards,
                  style: FilledButton.styleFrom(
                    backgroundColor: BrandConfig.navy,
                    foregroundColor: BrandConfig.onNavy,
                    minimumSize: const Size(0, AppSpacing.minTouch),
                    shape: const StadiumBorder(),
                    textStyle: text.labelMedium,
                  ),
                  icon: const Icon(Icons.redeem, size: 18),
                  label: Text(s.rewardsTitle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grey blocks where the cards will be; no texts or numbers.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    const row = Row(
      children: [
        Expanded(child: HomeSkeleton(height: 156)),
        SizedBox(width: AppSpacing.md),
        Expanded(child: HomeSkeleton(height: 156)),
      ],
    );
    return const Column(
      children: [
        HomeSkeleton(height: 76),
        SizedBox(height: AppSpacing.md),
        row,
        SizedBox(height: AppSpacing.md),
        row,
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.section * 2),
      child: Column(
        children: [
          Icon(icon, size: 48, color: c.onSurfaceVariant),
          const SizedBox(height: AppSpacing.md),
          Text(text,
              textAlign: TextAlign.center,
              style: AppTextStyles.textTheme.bodyLarge
                  ?.copyWith(color: c.onSurfaceVariant)),
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: c.primary,
                side: BorderSide(color: c.outlineVariant),
                minimumSize: const Size(120, AppSpacing.minTouch),
                shape: const StadiumBorder(),
              ),
              child: Text(AppLocalizations.of(context).exploreRetry),
            ),
          ],
        ],
      ),
    );
  }
}
