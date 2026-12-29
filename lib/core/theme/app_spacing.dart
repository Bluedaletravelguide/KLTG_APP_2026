import 'package:flutter/material.dart';

/// Spacing from Stitch (4px base grid). Use these instead of raw numbers.
abstract final class AppSpacing {
  static const double xs = 4; // gutter-xs
  static const double sm = 8; // gutter-sm
  static const double md = 12; // gutter-md
  static const double lg = 16; // gutter-lg
  static const double xl = 20; // gutter-xl
  static const double section = 24; // between major sections
  static const double page = 16; // page-margin (left/right)

  /// Minimum touch target (Stitch and SRS NFR-06: at least 44px).
  static const double minTouch = 44;
}

/// Corner radius from Stitch.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12; // buttons, search inputs
  static const double lg = 16; // photo cards
  static const double xl = 20; // hero banners
  static const double xxl = 24; // bottom sheet / modal top corners
  static const double full = 9999; // pills and chips
}

/// The one card edge: a soft navy shadow and a 1px outline. Use it as
/// `BoxDecoration(boxShadow: context.cardShadow)`, which picks the light or
/// dark one.
///
/// The outline is a 1px shadow ring just outside the card, so it takes no
/// room and shows whatever is drawn inside the card.
abstract final class AppShadows {
  static const cardLight = [
    BoxShadow(
      color: Color(0x141B1F5E), // navy at 8%
      offset: Offset(0, 4),
      blurRadius: 16,
    ),
    BoxShadow(color: Color(0xFFE3E7F0), spreadRadius: 1),
  ];

  /// Shadows don't show on the dark page: only a faint outline.
  static const cardDark = [
    BoxShadow(color: Color(0xFF2F3238), spreadRadius: 1),
  ];
}

/// Motion from Stitch.
abstract final class AppMotion {
  static const stateChange = Duration(milliseconds: 120);
  static const stateChangeCurve = Curves.easeOut;

  /// The dock's active pill and Passport medallion.
  static const dockSwitch = Duration(milliseconds: 200);

  static const surfaceEnter = Duration(milliseconds: 260);
  static const surfaceEnterCurve = Cubic(0.2, 0, 0, 1);

  /// Passport stamp press-and-ink reveal (slight overshoot).
  static const stampReveal = Duration(milliseconds: 280);
  static const stampRevealCurve = Cubic(0.34, 1.56, 0.64, 1);
}
