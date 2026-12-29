import 'package:kltheguide/l10n/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/features/passport/widgets/stamp_badge.dart';

/// Ring colours for partners without their own, one per category. Dark
/// enough for white text, and shown on white in dark mode too.
final _categoryColors = [
  AppColors.light.primary,
  AppColors.light.secondary,
  AppExtraColors.light.success,
  AppColors.dark.inversePrimary,
  AppColors.light.tertiary,
];

/// The badge's colour: the partner's own, else its category's among all
/// [categories].
Color partnerColor(PartnerPlace place, List<String> categories) {
  if (place.color != null) return Color(place.color!);
  final index = categories.indexOf(place.category ?? '');
  return _categoryColors[index < 0 ? 0 : index % _categoryColors.length];
}

const _categoryIcons = <(IconData, Set<String>)>[
  (Icons.local_cafe, {'cafe', 'cafes', 'café', 'cafés', 'coffee', 'tea'}),
  (Icons.restaurant, {
    'food', 'restaurant', 'restaurants', 'dining', 'eat', 'eatery', //
  }),
  (Icons.local_bar, {'bar', 'bars', 'nightlife', 'pub', 'pubs'}),
  (Icons.hotel, {'hotel', 'hotels', 'stay', 'stays', 'accommodation'}),
  (Icons.shopping_bag, {
    'shop', 'shops', 'shopping', 'retail', 'mall', 'malls', 'fashion', //
  }),
  (Icons.spa, {'spa', 'spas', 'wellness', 'beauty', 'massage'}),
  (Icons.museum, {
    'museum', 'museums', 'gallery', 'galleries', 'art', 'culture', 'heritage', //
  }),
  (Icons.attractions, {
    'attraction', 'attractions', 'activity', 'activities', 'entertainment', //
  }),
  (Icons.medical_services, {'medical', 'health', 'clinic', 'clinics'}),
];

/// An icon for the server's category name; a shop front if none fits.
IconData partnerCategoryIcon(String? category) {
  final words = (category ?? '').toLowerCase().split(RegExp(r'[\s&/,_-]+'));
  for (final (icon, names) in _categoryIcons) {
    if (words.any(names.contains)) return icon;
  }
  return Icons.storefront;
}

/// A partner's round badge: a thick ring in [color] around the logo, with
/// the check-in date on a ribbon. Grey with a lock until earned. Drawn like
/// a picture: its texts scale with [size], not with the phone's text size.
class PartnerBadge extends StatelessWidget {
  const PartnerBadge({
    super.key,
    required this.place,
    required this.color,
    required this.isEarned,
    this.size = 96,
  });

  final PartnerPlace place;
  final Color color;
  final bool isEarned;

  /// Diameter of the badge.
  final double size;

  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final dark = c.brightness == Brightness.dark;
    // Light behind the logo in dark mode too: logos are made for white.
    final fill = isEarned
        ? Colors.white
        : dark
            ? AppColors.light.outlineVariant
            : AppColors.light.surfaceContainerLow;
    final at = place.collectedAt;
    final unit = size / 96;

    final Widget icon = Icon(
      partnerCategoryIcon(place.category),
      size: 40 * unit,
      color: isEarned ? color : AppColors.light.outline,
    );
    final logoSize = 54 * unit;
    Widget centre = place.logo == null
        ? icon
        : CachedNetworkImage(
            imageUrl: place.logo!,
            cacheManager: AppImageCache.instance,
            width: logoSize,
            height: logoSize,
            memCacheWidth:
                (logoSize * MediaQuery.devicePixelRatioOf(context)).round(),
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            fadeInDuration: Duration.zero,
            placeholder: (_, __) => const SizedBox.shrink(),
            errorWidget: (_, __, ___) => Center(child: icon),
          );
    if (!isEarned && place.logo != null) {
      centre = Opacity(
        opacity: 0.5,
        child: ColorFiltered(colorFilter: _greyscale, child: centre),
      );
    }

    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // A thin light edge keeps a dark ring visible in dark mode.
              Container(
                padding: EdgeInsets.all(2 * unit),
                decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 9 * unit,
                      color: isEarned
                          ? color
                          : dark
                              ? c.outline
                              : c.outlineVariant,
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              centre,
              if (!isEarned)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 26 * unit,
                    height: 26 * unit,
                    decoration: BoxDecoration(
                      color: c.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.lock_outline,
                        size: 16 * unit, color: c.onSurfaceVariant),
                  ),
                )
              else if (at != null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _Ribbon(
                      label: stampDateLabel(context.l10n, at), color: color, unit: unit),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ribbon extends StatelessWidget {
  const _Ribbon({required this.label, required this.color, required this.unit});

  final String label;
  final Color color;
  final double unit;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RibbonPainter(color),
      child: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: 11 * unit, vertical: 4 * unit),
        child: Text(
          label,
          style: AppTextStyles.monoMedium.copyWith(
            // The server's colour may be a light one.
            color: color.computeLuminance() > 0.18
                ? AppColors.light.onSurface
                : Colors.white,
            fontSize: 10 * unit,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// A flat ribbon with notched ends and a white outline.
class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final notch = size.height * 0.3;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - notch, size.height / 2)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(notch, size.height / 2)
      ..close();
    canvas
      ..drawPath(
          path,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = size.height * 0.16)
      ..drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) => oldDelegate.color != color;
}
