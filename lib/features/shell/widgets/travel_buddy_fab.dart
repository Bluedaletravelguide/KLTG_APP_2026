import 'package:kltheguide/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_theme.dart';

/// The small round Travel Buddy button from the design: 48px orange circle
/// with the `smart_toy` icon in deep ink.
class TravelBuddyFab extends StatelessWidget {
  const TravelBuddyFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const double size = 48;

  @override
  Widget build(BuildContext context) {
    final extra = context.tokenExtraColors;
    return Tooltip(
      message: context.l10n.buddyOpen,
      child: Semantics(
        button: true,
        label: context.l10n.buddyOpen,
        excludeSemantics: true,
        child: Material(
          color: extra.accent,
          shape: const CircleBorder(),
          elevation: 6,
          shadowColor: Colors.black45,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(Icons.smart_toy, size: 24, color: extra.onAccent),
            ),
          ),
        ),
      ),
    );
  }

  /// Gap between the button and the dock's medallion / screen edge.
  static const double margin = AppSpacing.lg;

  /// Space a tab's root page leaves below its content, on top of the
  /// dock's height (`MediaQuery.paddingOf(context).bottom`), so the end of
  /// the page scrolls clear of the button.
  static const double clearance = size + margin + AppSpacing.lg;
}
