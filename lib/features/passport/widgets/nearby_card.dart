import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/passport_view_model.dart';
import 'package:kltheguide/features/passport/widgets/check_in_widgets.dart';
import 'package:kltheguide/features/passport/widgets/passport_panel.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// Members: the nearest stamp or partner still to collect with "Check in" when close
/// enough, or what is missing to find it (permission, location off).
class NearbyCard extends StatelessWidget {
  const NearbyCard({super.key, required this.vm, required this.onCheckIn});

  final PassportViewModel vm;
  final void Function(CheckInPlace place) onCheckIn;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return switch (vm.nearbyStatus) {
      NearbyStatus.idle => const SizedBox.shrink(),
      NearbyStatus.needsPermission => _LocationCard(
          text: s.passportLocationWhy,
          button: s.passportUseLocation,
          onPressed: () => vm.locate(ask: true),
        ),
      NearbyStatus.denied => _LocationCard(
          text: '${s.passportLocationDenied}\n${s.passportLocationWhy}',
          button: s.exploreRetry,
          onPressed: () => vm.locate(ask: true),
        ),
      NearbyStatus.deniedForever => _LocationCard(
          text: s.passportLocationBlocked,
          button: s.passportOpenSettings,
          onPressed: vm.openAppSettings,
        ),
      NearbyStatus.serviceOff => _LocationCard(
          text: s.passportLocationOff,
          button: s.passportTurnOnLocation,
          onPressed: vm.openLocationSettings,
        ),
      NearbyStatus.noFix => _LocationCard(
          text: s.passportNoFix,
          button: s.exploreRetry,
          onPressed: vm.locate,
        ),
      NearbyStatus.locating => PassportPanel(
          icon: Icons.my_location,
          trailing: const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          child: Text(s.passportLocating,
              style: AppTextStyles.textTheme.bodyMedium
                  ?.copyWith(color: context.tokenColors.onSurfaceVariant)),
        ),
      NearbyStatus.ready => switch (vm.nearby) {
          null => const SizedBox.shrink(),
          final nearby => _Nearest(
              vm: vm,
              nearby: nearby,
              onCheckIn: () => onCheckIn(nearby.place),
            ),
        },
    };
  }
}

class _Nearest extends StatelessWidget {
  const _Nearest({
    required this.vm,
    required this.nearby,
    required this.onCheckIn,
  });

  final PassportViewModel vm;
  final NearbyPlace nearby;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final near = nearby.isWithinReach;
    final distance = distanceLabel(s, nearby.distanceM);
    return PassportPanel(
      icon: Icons.my_location,
      highlighted: near,
      trailing: near
          ? CheckInButton(
              vm: vm,
              place: nearby.place,
              onPressed: onCheckIn,
              compact: true,
            )
          : IconButton(
              onPressed: vm.isCheckingIn ? null : vm.locate,
              tooltip: s.passportRefreshLocation,
              color: c.primary,
              icon: const Icon(Icons.refresh),
            ),
      footer: vm.failure == null ? null : CheckInFailureView(vm: vm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              HomeChip(
                label: switch (nearby.place) {
                  StampPlace() => s.passportKindStamp,
                  PartnerPlace() => s.passportKindPartner,
                },
                background: c.primaryContainer,
                foreground: c.onPrimaryContainer,
              ),
              Text(
                near
                    ? s.passportGpsNearby(distance)
                    : s.passportNearest(distance),
                style: text.labelMedium?.copyWith(color: c.secondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            near ? s.passportNear(nearby.place.name) : nearby.place.name,
            style: text.titleMedium?.copyWith(color: c.onSurface),
          ),
        ],
      ),
    );
  }
}

/// Explains what is missing, with one button to fix it.
class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.text,
    required this.button,
    required this.onPressed,
  });

  final String text;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final style = AppTextStyles.textTheme;
    return PassportPanel(
      icon: Icons.location_on_outlined,
      footer: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: c.primary,
            side: BorderSide(color: c.outlineVariant),
            minimumSize: const Size.fromHeight(AppSpacing.minTouch),
            shape: const StadiumBorder(),
            textStyle: style.labelLarge,
          ),
          child: Text(button, textAlign: TextAlign.center),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).passportLocationTitle,
              style: style.titleMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.xs),
          Text(text,
              style: style.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
        ],
      ),
    );
  }
}
