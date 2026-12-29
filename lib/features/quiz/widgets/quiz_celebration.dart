import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_theme.dart';

/// A short, one-time confetti burst over the result on bonus days. Nothing
/// when the phone asks for reduced motion.
class QuizCelebration extends StatefulWidget {
  const QuizCelebration({super.key});

  @override
  State<QuizCelebration> createState() => _QuizCelebrationState();
}

class _QuizCelebrationState extends State<QuizCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    final extra = context.tokenExtraColors;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_controller, [
            extra.accent,
            extra.success,
            context.tokenColors.primary,
          ]),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, this.colors) : super(repaint: progress);

  final Animation<double> progress;
  final List<Color> colors;

  static const _pieces = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t == 0 || t == 1) return;
    final origin = Offset(size.width / 2, size.height * 0.25);
    final paint = Paint();
    for (var i = 0; i < _pieces; i++) {
      // Spread evenly round the circle, at three speeds.
      final angle = 2 * math.pi * i / _pieces;
      final reach = size.width * (0.3 + 0.12 * (i % 3));
      final out = Curves.easeOutCubic.transform(t);
      final position = origin +
          Offset(math.cos(angle) * reach * out,
              math.sin(angle) * reach * out + 160 * t * t);
      paint.color = colors[i % colors.length].withValues(alpha: 1 - t * t);
      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(angle + t * 6)
        ..drawRect(const Rect.fromLTWH(-4, -2.5, 8, 5), paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors;
}
