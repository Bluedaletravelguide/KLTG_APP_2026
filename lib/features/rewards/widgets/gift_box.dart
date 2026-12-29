import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_theme.dart' show ThemeContextX;
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';

/// The design's navy-to-orange card behind a gift box, the same in dark
/// mode.
class GiftCard extends StatelessWidget {
  const GiftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              BrandConfig.navy,
              BrandConfig.navy,
              AppColors.light.secondary,
            ],
          ),
          boxShadow: context.cardShadow,
        ),
        child: child,
      );
}

/// The wrapped gift with its question mark, inside a ring that fills up to
/// [progress] (0–1); null for a guest: the empty ring.
class GiftRing extends StatelessWidget {
  const GiftRing({super.key, required this.progress, this.size = 160});

  final double? progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress ?? 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              curve: AppMotion.surfaceEnterCurve,
              builder: (_, value, __) =>
                  CustomPaint(painter: _RingPainter(value)),
            ),
            Center(child: GiftArt(size: size * 0.6)),
          ],
        ),
      ),
    );
  }
}

/// The wrapped gift with its question mark.
class GiftArt extends StatelessWidget {
  const GiftArt({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: _GiftPainter()),
              // The badge's "?" (circle at 76, 24 of the 100-wide drawing).
              Align(
                alignment: const Alignment(0.6, -0.6),
                child: MediaQuery.withNoTextScaling(
                  child: Text('?',
                      style: AppTextStyles.textTheme.displaySmall?.copyWith(
                          fontSize: size * 14 / 96,
                          height: 1,
                          color: BrandConfig.navy)),
                ),
              ),
            ],
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
        center: size.center(Offset.zero), radius: size.width * 70 / 160);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 20
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(
        rect,
        paint
          ..color = AppColors.light.primaryContainer.withValues(alpha: 0.22));
    if (value <= 0) return;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value.clamp(0, 1), false,
        paint..color = BrandConfig.orange);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.value != value;
}

/// The design's gift box, drawn on a 100 x 100 grid.
class _GiftPainter extends CustomPainter {
  const _GiftPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final light = AppColors.light;
    final dark = AppColors.dark;
    void polygon(List<Offset> points, Color color) => canvas.drawPath(
        Path()..addPolygon(points, true), Paint()..color = color);

    canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 88), width: 56, height: 10),
        Paint()..color = light.onPrimaryContainer.withValues(alpha: 0.45));
    // The box, then the ribbon down its sides.
    polygon(
        const [Offset(22, 44), Offset(50, 54), Offset(50, 84), Offset(22, 72)],
        dark.onPrimary);
    polygon(
        const [Offset(78, 44), Offset(50, 54), Offset(50, 84), Offset(78, 72)],
        BrandConfig.navy);
    polygon(const [
      Offset(33, 48),
      Offset(40, 50.5),
      Offset(40, 80),
      Offset(33, 77)
    ], BrandConfig.orange);
    polygon(const [
      Offset(60, 50.5),
      Offset(67, 48),
      Offset(67, 77),
      Offset(60, 80)
    ], dark.secondary);
    // The lid.
    polygon(
        const [Offset(18, 36), Offset(50, 26), Offset(82, 36), Offset(50, 47)],
        light.secondaryContainer);
    polygon(
        const [Offset(18, 36), Offset(50, 47), Offset(50, 54), Offset(18, 43)],
        BrandConfig.orange);
    polygon(
        const [Offset(82, 36), Offset(50, 47), Offset(50, 54), Offset(82, 43)],
        light.secondary);
    // The bow.
    canvas.drawPath(
        Path()
          ..moveTo(50, 32)
          ..cubicTo(42, 32, 36, 24, 41, 20)
          ..cubicTo(46, 17, 50, 24, 50, 32),
        Paint()..color = BrandConfig.orange);
    canvas.drawPath(
        Path()
          ..moveTo(50, 32)
          ..cubicTo(58, 32, 64, 24, 59, 20)
          ..cubicTo(54, 17, 50, 24, 50, 32),
        Paint()..color = dark.secondary);
    // The badge.
    canvas.drawCircle(const Offset(76, 24), 14,
        Paint()..color = BrandConfig.orange.withValues(alpha: 0.35));
    canvas.drawCircle(
        const Offset(76, 24), 10.5, Paint()..color = BrandConfig.onNavy);
  }

  @override
  bool shouldRepaint(_GiftPainter oldDelegate) => false;
}
