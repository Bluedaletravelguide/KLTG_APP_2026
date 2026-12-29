import 'package:kltheguide/l10n/app_formats.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/passport_view_model.dart';
import 'package:kltheguide/features/passport/widgets/check_in_widgets.dart';
import 'package:kltheguide/features/passport/widgets/partner_badge.dart';
import 'package:kltheguide/features/passport/widgets/stamp_badge.dart';
import 'package:kltheguide/l10n/category_names.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// One landmark or partner: photo, description, Google Maps and "Check in"
/// (or "Sign in" for guests). Closes itself when the check-in gives a stamp
/// or badge.
class CheckInSheet extends StatelessWidget {
  const CheckInSheet._(this.placeId, this.host);

  final int placeId;

  /// The page the sheet was opened from (Sign in needs the shell above it).
  final BuildContext host;

  static Future<void> show(BuildContext context, CheckInPlace place) async {
    final vm = context.read<PassportViewModel>()
      ..clearFailure()
      ..logDetailOpen(place);
    await showModalBottomSheet<void>(
      context: context,
      // Above the bottom bar and the Travel Buddy button.
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: homeCardColor(context.tokenColors),
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: vm,
        child: CheckInSheet._(place.id, context),
      ),
    );
    vm.clearFailure();
  }

  Future<void> _checkIn(BuildContext context, CheckInPlace place) async {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final inked = await context.read<PassportViewModel>().checkIn(place);
    if (inked && (route?.isCurrent ?? false)) navigator.pop();
  }

  Future<void> _open(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('CheckInSheet: $e');
    }
  }

  void _openMaps(CheckInPlace place) => _open(Uri.https('www.google.com',
      '/maps/search/', {'api': '1', 'query': '${place.lat},${place.lng}'}));

  void _signIn(BuildContext context) {
    Navigator.of(context).pop();
    if (host.mounted) showSignIn(host);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PassportViewModel>();
    final place = vm.placeById(placeId);
    if (place == null) {
      // The session changed under the sheet: the list is loading again.
      return const SizedBox(
          height: 200, child: Center(child: CircularProgressIndicator()));
    }
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    final partner = place is PartnerPlace ? place : null;
    final at = place.collectedAt;
    final inked = place.isCollected &&
        vm.celebration?.placeId != place.id; // Not before it has landed.
    final badge = switch (place) {
      StampPlace() => StampBadge(place: place, isInked: inked, size: 144),
      PartnerPlace() => PartnerBadge(
          place: place,
          color: partnerColor(place, vm.partners?.categories ?? const []),
          isEarned: inked,
          size: 144),
    };
    final outlined = OutlinedButton.styleFrom(
      foregroundColor: c.primary,
      side: BorderSide(color: c.outlineVariant),
      minimumSize: const Size.fromHeight(AppSpacing.minTouch),
      shape: const StadiumBorder(),
      textStyle: text.labelLarge,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 0, AppSpacing.page, AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (place.image != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: LayoutBuilder(
                builder: (context, box) => CachedNetworkImage(
                  imageUrl: place.image!,
                  cacheManager: AppImageCache.instance,
                  height: 180,
                  width: box.maxWidth,
                  memCacheWidth: AppImageCache.coverCacheWidth(context,
                      width: box.maxWidth, height: 180),
                  fit: BoxFit.cover,
                  placeholder: (_, __) => ColoredBox(color: c.surfaceContainer),
                  errorWidget: (_, __, ___) => Center(child: badge),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ] else ...[
            Center(child: badge),
            const SizedBox(height: AppSpacing.md),
          ],
          Semantics(
            header: true,
            child: Text(place.name,
                style: text.headlineMedium?.copyWith(color: c.onSurface)),
          ),
          if (partner?.category != null)
            Text(categoryName(s, partner!.category!),
                style: text.labelLarge?.copyWith(color: c.secondary)),
          if (inked) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(Icons.verified, size: 18, color: extra.success),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    at == null
                        ? s.passportCollected
                        : s.passportCollectedOn(
                            AppFormats.longDate(s, stampCityTime(at))),
                    style: text.labelLarge?.copyWith(color: extra.success),
                  ),
                ),
              ],
            ),
          ],
          if (partner?.address != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined,
                    size: 20, color: c.onSurfaceVariant),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(partner!.address!,
                      style: text.bodyMedium?.copyWith(color: c.onSurface)),
                ),
              ],
            ),
          ],
          if (place.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(place.description,
                style: text.bodyLarge?.copyWith(color: c.onSurfaceVariant)),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (partner case PartnerPlace(:final reviewUrl?)) ...[
            OutlinedButton.icon(
              onPressed: () {
                vm.logReviewOpen(partner);
                _open(reviewUrl);
              },
              style: outlined,
              icon: const Icon(Icons.article_outlined, size: 20),
              label: Text(s.passportReadReview),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          OutlinedButton.icon(
            onPressed: () => _openMaps(place),
            style: outlined,
            icon: const Icon(Icons.map_outlined, size: 20),
            label: Text(s.passportOpenMaps),
          ),
          if (!vm.isMember) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => _signIn(context),
              style: FilledButton.styleFrom(
                backgroundColor: extra.accent,
                foregroundColor: extra.onAccent,
                minimumSize: const Size.fromHeight(AppSpacing.minTouch),
                shape: const StadiumBorder(),
                textStyle: text.labelLarge,
              ),
              child: Text(s.authSignIn),
            ),
          ] else if (place.isCollected) ...[
            // Nothing left to do here.
          ] else if (partner?.isQrOnly ?? false) ...[
            const SizedBox(height: AppSpacing.md),
            Text(s.passportQrOnly,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
          ] else if (partner != null &&
              (vm.distanceTo(partner) ?? 0) > partner.radiusM) ...[
            // Partners: "Check in" only when nearby.
            const SizedBox(height: AppSpacing.md),
            if (vm.failure == null)
              Text(
                  s.passportTooFar(distanceLabel(s, vm.distanceTo(partner)!),
                      distanceLabel(s, partner.radiusM)),
                  style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: vm.isCheckingIn ||
                      vm.nearbyStatus == NearbyStatus.locating
                  ? null
                  : () => vm
                    ..clearFailure()
                    ..locate(),
              style: outlined,
              icon: const Icon(Icons.my_location, size: 20),
              label: Text(s.passportRefreshLocation),
            ),
          ] else ...[
            if (!vm.hasLocationAccess) ...[
              // Said before the button can bring up the system prompt.
              const SizedBox(height: AppSpacing.md),
              Text(s.passportLocationWhy,
                  style: text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
            ],
            const SizedBox(height: AppSpacing.md),
            CheckInButton(
              vm: vm,
              place: place,
              onPressed: () => _checkIn(context, place),
            ),
          ],
          CheckInFailureView(vm: vm),
        ],
      ),
    );
  }
}
