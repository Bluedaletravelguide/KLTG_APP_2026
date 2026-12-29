import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/features/passport/passport_view_model.dart';
import 'package:kltheguide/generated/l10n.dart';

/// "45 m", or "1.2 km" from a kilometre up.
String distanceLabel(S s, num metres) => metres.round() < 1000
    ? s.passportMetres(metres.round())
    : s.passportKilometres(NumberFormat('0.0').format(metres / 1000));

/// The orange "Check in" button; a spinner while the server decides.
class CheckInButton extends StatelessWidget {
  const CheckInButton({
    super.key,
    required this.vm,
    required this.place,
    required this.onPressed,
    this.compact = false,
  });

  final PassportViewModel vm;
  final CheckInPlace place;
  final VoidCallback onPressed;

  /// The small button of the "You're near" card.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final extra = context.tokenExtraColors;
    final retry = switch (vm.failure?.problem) {
      CheckInProblem.offline || CheckInProblem.other => true,
      _ => false,
    };
    return FilledButton(
      // Off during any check-in, so it can't be sent twice.
      onPressed: vm.isCheckingIn ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: extra.accent,
        foregroundColor: extra.onAccent,
        disabledBackgroundColor: extra.accent.withValues(alpha: 0.5),
        disabledForegroundColor: extra.onAccent,
        minimumSize: Size(compact ? 84 : 0, AppSpacing.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        shape: const StadiumBorder(),
        elevation: compact ? 1 : 0,
        textStyle: compact
            ? AppTextStyles.textTheme.labelMedium
            : AppTextStyles.textTheme.labelLarge,
      ),
      child: vm.checkingInId == place.id
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: extra.onAccent),
            )
          : Text(retry ? s.exploreRetry : s.passportCheckIn,
              textAlign: TextAlign.center),
    );
  }
}

/// Why the last check-in gave no stamp or badge, with the way to fix it.
class CheckInFailureView extends StatelessWidget {
  const CheckInFailureView({super.key, required this.vm});

  final PassportViewModel vm;

  static String _text(S s, CheckInFailure f) => switch (f.problem) {
        CheckInProblem.tooFar => s.passportTooFar(
            distanceLabel(s, f.distanceM!), distanceLabel(s, f.radiusM!)),
        CheckInProblem.inaccurate => s.passportInaccurate,
        CheckInProblem.approximateOnly => s.passportApproximate,
        CheckInProblem.mock => s.passportMock,
        CheckInProblem.rateLimited => s.passportRateLimited,
        CheckInProblem.notFound => s.passportNotFound,
        CheckInProblem.alreadyStamped => s.passportAlready,
        CheckInProblem.alreadyEarned => s.passportAlreadyEarned,
        CheckInProblem.qrOnly => s.passportQrOnly,
        CheckInProblem.offline => s.authOffline,
        CheckInProblem.denied => s.passportLocationDenied,
        CheckInProblem.deniedForever => s.passportLocationBlocked,
        CheckInProblem.serviceOff => s.passportLocationOff,
        CheckInProblem.noFix => s.passportNoFix,
        CheckInProblem.other =>
          f.message.isEmpty ? s.passportCheckInFailed : f.message,
      };

  @override
  Widget build(BuildContext context) {
    final failure = vm.failure;
    if (failure == null) return const SizedBox.shrink();
    final s = S.of(context);
    final c = context.tokenColors;
    final info = failure.problem == CheckInProblem.alreadyStamped ||
        failure.problem == CheckInProblem.alreadyEarned;
    final foreground = info ? c.onSecondaryContainer : c.onErrorContainer;
    final (String, VoidCallback)? action = switch (failure.problem) {
      CheckInProblem.deniedForever || CheckInProblem.approximateOnly => (
          s.passportOpenSettings,
          vm.openAppSettings
        ),
      CheckInProblem.serviceOff => (
          s.passportTurnOnLocation,
          vm.openLocationSettings
        ),
      _ => null,
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: AppSpacing.md),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: info ? c.secondaryContainer : c.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_text(s, failure),
                style: AppTextStyles.textTheme.bodyMedium
                    ?.copyWith(color: foreground)),
            if (action != null)
              TextButton(
                onPressed: action.$2,
                style: TextButton.styleFrom(
                  foregroundColor: foreground,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, AppSpacing.minTouch),
                  textStyle: AppTextStyles.textTheme.labelLarge,
                ),
                child: Text(action.$1),
              ),
          ],
        ),
      ),
    );
  }
}
