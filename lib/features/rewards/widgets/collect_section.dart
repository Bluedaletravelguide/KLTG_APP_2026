import 'package:kltheguide/l10n/app_formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/rewards/reward_format.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:kltheguide/services/url_service.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Collect it at our office": the claim code, until when, and where.
class CollectSection extends StatelessWidget {
  const CollectSection({super.key, required this.claim, required this.office});

  final RewardClaim claim;
  final RewardOffice office;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final collectBy = claim.collectBy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(s.rewardsCollectTitle,
              style: AppTextStyles.sectionTitleSmall
                  .copyWith(color: c.onSurface)),
        ),
        const SizedBox(height: AppSpacing.md),
        HomeCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              ClaimCodeBox(code: claim.code, large: true),
              if (collectBy != null) ...[
                const SizedBox(height: AppSpacing.md),
                HomeChip(
                  label: s.rewardsCollectBy(rewardDate(context, collectBy)),
                  background: c.secondaryContainer,
                  foreground: c.onSecondaryContainer,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(s.rewardsBringId,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OfficeCard(office: office),
      ],
    );
  }
}

/// The claim code in the design's dashed-look box, with a copy button.
class ClaimCodeBox extends StatelessWidget {
  const ClaimCodeBox({
    super.key,
    required this.code,
    this.large = false,
    this.trailing,
  });

  final String code;
  final bool large;
  final Widget? trailing;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = AppLocalizations.of(context).rewardsCodeCopied;
    await Clipboard.setData(ClipboardData(text: code));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final style = AppTextStyles.monoMedium.copyWith(
      color: c.primary,
      fontSize: large ? 24 : null,
      height: large ? 30 / 24 : null,
      fontWeight: large ? FontWeight.w700 : null,
    );
    return CustomPaint(
      foregroundPainter: _DashedBorder(c.primary),
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
        constraints: const BoxConstraints(minHeight: 48),
        decoration: BoxDecoration(
          color: c.brightness == Brightness.dark
              ? c.surfaceContainer
              : c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Expanded(
              // Always on one line, so it can be read out to staff.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment:
                    large ? Alignment.center : AlignmentDirectional.centerStart,
                child: Text(code,
                    semanticsLabel: '${s.rewardsClaimCode} $code',
                    style: style),
              ),
            ),
            IconButton(
              onPressed: () => _copy(context),
              tooltip: s.rewardsCopyCode,
              color: c.primary,
              icon: const Icon(Icons.copy, size: 20),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5),
          const Radius.circular(AppRadius.md)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final metric in border.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 7) {
        canvas.drawPath(metric.extractPath(at, at + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => oldDelegate.color != color;
}

/// Name, address, hours, map and phone: only what the server sent.
class OfficeCard extends StatelessWidget {
  const OfficeCard({super.key, required this.office});

  final RewardOffice office;

  Uri? get _maps {
    if (office.mapsUrl != null) return office.mapsUrl;
    final address = office.address;
    return address == null
        ? null
        : Uri.https('www.google.com', '/maps/search/',
            {'api': '1', 'query': address.replaceAll(RegExp(r'\s+'), ' ')});
  }

  /// The address without the name, which the server repeats on its first
  /// line.
  String? get _address {
    final lines = office.address?.split('\n') ?? const <String>[];
    final rest = lines.length > 1 && lines.first.trim() == office.name
        ? lines.skip(1)
        : lines;
    return rest.isEmpty ? null : rest.join('\n');
  }

  Future<void> _openMaps(BuildContext context, Uri uri) async {
    context.read<AnalyticsService?>()?.logOfficeMapsOpen();
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('OfficeCard: $e');
    }
  }

  void _call(BuildContext context, String phone) {
    context.read<AnalyticsService?>()?.logOfficeCall();
    UrlService.callPhone(context, phone);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final muted = text.bodyMedium?.copyWith(color: c.onSurfaceVariant);
    if (office.isEmpty) {
      return HomeCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(s.rewardsOfficeMissing, style: muted),
      );
    }
    final hours = [
      if (office.weekdayHours case final h?) '${AppFormats.weekdayRange(s, 1, 5)} · $h',
      if (office.saturdayHours case final h?) '${AppFormats.weekday(s, 6)} · $h',
      if (office.sundayHours case final h?) '${AppFormats.weekday(s, 7)} · $h',
    ];
    final maps = _maps;
    final phone = office.phone;
    final buttons = [
      if (maps != null)
        FilledButton.icon(
          onPressed: () => _openMaps(context, maps),
          style: rewardNavyButton(),
          icon: const Icon(Icons.location_on_outlined, size: 18),
          label: Text(s.passportOpenMaps, textAlign: TextAlign.center),
        ),
      if (phone != null)
        OutlinedButton.icon(
          onPressed: () => _call(context, phone),
          style: rewardOutlinedButton(context)
              .copyWith(textStyle: WidgetStatePropertyAll(text.labelMedium)),
          icon: const Icon(Icons.call_outlined, size: 18),
          label: Text(s.rewardsCallUs, textAlign: TextAlign.center),
        ),
    ];
    return HomeCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(Icons.apartment,
                    size: 22, color: c.onPrimaryContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (office.name != null)
                      Text(office.name!,
                          style:
                              text.titleMedium?.copyWith(color: c.onSurface)),
                    if (_address case final address?)
                      Text(address, style: muted),
                    for (final line in hours)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.schedule, size: 16, color: c.secondary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(line,
                                  style: text.labelMedium
                                      ?.copyWith(color: c.secondary)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (buttons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            if (context.hasLargeText)
              for (final (i, button) in buttons.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                button,
              ]
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, button) in buttons.indexed) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.sm),
                      Expanded(child: button),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
