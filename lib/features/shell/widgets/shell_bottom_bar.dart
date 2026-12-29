import 'package:kltheguide/l10n/l10n.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';

/// The floating dock from the design (docs/design/nav): a rounded bar away
/// from the screen edges, with the Passport medallion raised in its centre.
///
/// Its height includes the medallion's overhang and the bottom safe area.
/// Used with `Scaffold.extendBody`, that whole height becomes the body's
/// `MediaQuery` bottom padding: pages add `MediaQuery.paddingOf(context)
/// .bottom` below their content (or use a SafeArea) to end clear of it.
/// Touches beside the medallion and around the dock go to the page behind.
class ShellBottomBar extends StatelessWidget {
  const ShellBottomBar({
    super.key,
    required this.currentTab,
    required this.onSelected,
  });

  final ShellTab currentTab;
  final ValueChanged<ShellTab> onSelected;

  /// How far the medallion rises above the dock.
  static const double overhang = 16;

  /// Keeps the tabs together on tablets and in landscape.
  static const double _maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final dock = context.tokenDockColors;
    final safe = MediaQuery.paddingOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md + safe.left,
        0,
        AppSpacing.md + safe.right,
        safe.bottom > 0 ? safe.bottom + AppSpacing.sm : AppSpacing.md,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          // Labels grow a little with the text size, then stop: five tabs
          // have to fit in one row.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Stack(
              children: [
                Positioned.fill(
                  top: overhang,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: dock.surface,
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      border: Border.all(color: dock.border),
                      boxShadow: dock.shadow,
                    ),
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final tab in ShellTab.values)
                          Expanded(
                            child: _TabButton(
                              tab: tab,
                              selected: tab == currentTab,
                              onTap: () => onSelected(tab),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final ShellTab tab;
  final bool selected;
  final VoidCallback onTap;

  static const double _minTouch = 48;

  /// Line height of labelMedium.
  static const double _labelHeight = 16;

  @override
  Widget build(BuildContext context) {
    final dock = context.tokenDockColors;
    final medallion = tab == ShellTab.passport;
    final labelColor = !selected
        ? dock.inactive
        : medallion
            ? dock.medallionLabel
            : dock.activeLabel;

    return Semantics(
      container: true,
      selected: selected,
      button: true,
      label: tab.label(context.l10n),
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        // The medallion and the pill show the change: no square highlight.
        containedInkWell: !medallion,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        highlightColor: medallion ? Colors.transparent : null,
        splashColor: medallion ? Colors.transparent : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minTouch),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (medallion)
                _Medallion(tab: tab, selected: selected)
              else
                _PillIcon(tab: tab, selected: selected),
              const SizedBox(height: AppSpacing.xs),
              // Shrinks to fit on narrow phones. One height for all, so
              // the icons stay in line.
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(_labelHeight),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tab.label(context.l10n),
                    maxLines: 1,
                    style: AppTextStyles.textTheme.labelMedium?.copyWith(
                      color: labelColor,
                      fontWeight: selected ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// No motion when the phone asks for reduced motion.
Duration _duration(BuildContext context, Duration normal) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;

/// A normal tab's icon, on a filled pill when active.
class _PillIcon extends StatelessWidget {
  const _PillIcon({required this.tab, required this.selected});

  final ShellTab tab;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final dock = context.tokenDockColors;
    return AnimatedContainer(
      duration: _duration(context, AppMotion.dockSwitch),
      curve: AppMotion.stateChangeCurve,
      width: selected ? 44 : 32,
      height: 32,
      decoration: BoxDecoration(
        color: selected ? dock.pill : dock.pill.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Icon(
        selected ? tab.selectedIcon : tab.icon,
        size: selected ? 20 : 22,
        color: selected ? dock.onPill : dock.inactive,
      ),
    );
  }
}

/// The Passport circle: an orange ring when inactive; solid orange with a
/// dashed inner ring when active.
class _Medallion extends StatelessWidget {
  const _Medallion({required this.tab, required this.selected});

  final ShellTab tab;
  final bool selected;

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    final dock = context.tokenDockColors;
    final accent = context.tokenExtraColors.accent;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1 : 0),
      duration: _duration(context, AppMotion.dockSwitch),
      curve: AppMotion.stateChangeCurve,
      builder: (context, t, icon) => Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.lerp(dock.surface, accent, t),
          border: Border.all(color: accent, width: 2),
          boxShadow: dock.medallionShadow,
        ),
        child: CustomPaint(
          painter: _DashedRingPainter(
              dock.onMedallion.withValues(alpha: t)),
          child: icon,
        ),
      ),
      child: Icon(
        selected ? tab.selectedIcon : tab.icon,
        size: 24,
        color: selected ? dock.onMedallion : dock.medallionIcon,
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter(this.color);

  final Color color;

  static const double _radius = 22.5;
  static const int _dashes = 24;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final ring = Rect.fromCircle(center: size.center(Offset.zero), radius: _radius);
    const step = 2 * math.pi / _dashes;
    for (var i = 0; i < _dashes; i++) {
      canvas.drawArc(ring, i * step, step / 2, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}
