import 'package:kltheguide/l10n/app_formats.dart';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// The check-in day on the city's clock, whatever the phone's time zone.
DateTime stampCityTime(DateTime utc) =>
    utc.toUtc().add(BrandConfig.cityUtcOffset);

/// "12 NOV".
String stampDateLabel(AppLocalizations l, DateTime utc) =>
    AppFormats.dayMonth(l, stampCityTime(utc)).toUpperCase();

/// Up to three initials ("Batu Caves" -> "BC").
String stampInitials(String name) => name
    .split(RegExp(r'\s+'))
    .map((word) => word.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), ''))
    .where((word) => word.isNotEmpty)
    .take(3)
    .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
    .join();

/// A round stamp: the artwork with the check-in date, or a grey "Locked"
/// circle. Drawn like a picture: its texts scale with [size], not with the
/// phone's text size (the card around it says the same in normal text).
class StampBadge extends StatelessWidget {
  const StampBadge({
    super.key,
    required this.place,
    required this.isInked,
    this.size = 96,
  });

  final StampPlace place;
  final bool isInked;

  /// Diameter of the circle.
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: MediaQuery.withNoTextScaling(
          child: isInked ? _inked(context) : _locked(context),
        ),
      ),
    );
  }

  /// The artwork's own circle, as a part of its square image: the image is
  /// drawn larger, so that its circle fills [size].
  static const _circle = 0.885;

  Widget _inked(BuildContext context) {
    // The circle behind the stamp is light in dark mode too, so without a
    // colour from the server the light theme's primary is used.
    final ink = Color(place.stampColor ?? AppColors.light.primary.toARGB32());
    final fallback = _InitialsStamp(place: place, ink: ink, size: size);
    final stampedAt = place.stampedAt;
    final image = size / _circle;
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        if (place.stampImage == null)
          fallback
        else
          OverflowBox(
            maxWidth: image,
            maxHeight: image,
            child: CachedNetworkImage(
              imageUrl: place.stampImage!,
              cacheManager: AppImageCache.instance,
              width: image,
              height: image,
              memCacheWidth:
                  (image * MediaQuery.devicePixelRatioOf(context)).round(),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              fadeInDuration: Duration.zero,
              placeholder: (_, __) => const SizedBox.shrink(),
              errorWidget: (_, __, ___) => Center(child: fallback),
            ),
          ),
        if (stampedAt != null)
          // Just below the artwork's label.
          Align(
            alignment: const Alignment(0, 0.49),
            child: Text(
              stampDateLabel(context.l10n, stampedAt),
              style: AppTextStyles.monoMedium.copyWith(
                color: ink,
                fontSize: size * 10 / 96,
                height: 1,
              ),
            ),
          ),
      ],
    );
  }

  Widget _locked(BuildContext context) {
    final c = context.tokenColors;
    return CustomPaint(
      painter: DashedCirclePainter(
        c.outlineVariant,
        fill: (c.brightness == Brightness.dark
                ? c.surfaceContainer
                : c.surfaceContainerLow)
            .withValues(alpha: 0.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline,
              size: size * 24 / 96, color: c.onSurfaceVariant),
          SizedBox(height: size * 4 / 96),
          Text(
            AppLocalizations.of(context).passportLocked,
            style: AppTextStyles.textTheme.labelMedium
                ?.copyWith(color: c.onSurfaceVariant, fontSize: size * 12 / 96),
          ),
        ],
      ),
    );
  }
}

/// Stands in for missing artwork: a dashed circle with the place's
/// initials, slightly tilted like the real stamps.
class _InitialsStamp extends StatelessWidget {
  const _InitialsStamp({
    required this.place,
    required this.ink,
    required this.size,
  });

  final StampPlace place;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: DashedCirclePainter(ink),
        child: Align(
          alignment: const Alignment(0, -0.12),
          child: Transform.rotate(
            angle: -0.07,
            child: Text(
              stampInitials(place.name),
              style: AppTextStyles.monoMedium.copyWith(
                color: ink,
                fontSize: size * 0.22,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashedCirclePainter extends CustomPainter {
  const DashedCirclePainter(this.color, {this.stroke = 2, this.fill});

  final Color color;
  final double stroke;

  /// Fills the circle inside the dashes.
  final Color? fill;

  static const _dashes = 44;

  @override
  void paint(Canvas canvas, Size size) {
    if (fill != null) {
      canvas.drawOval(Offset.zero & size, Paint()..color = fill!);
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    const step = 2 * math.pi / _dashes;
    for (var i = 0; i < _dashes; i++) {
      canvas.drawArc(rect, i * step, step * 0.6, false, paint);
    }
  }

  @override
  bool shouldRepaint(DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.stroke != stroke ||
      oldDelegate.fill != fill;
}
