import 'package:flutter/material.dart';
import 'package:kltheguide/constants/app_colors.dart';
import 'package:kltheguide/core/theme/app_colors.dart' as tokens;
import 'package:kltheguide/core/theme/app_text_styles.dart' show AppFonts;
import 'app_component_colors.dart';

/// The app's theme. Page, surface and scheme colours are the design tokens
/// (`lib/core/theme/app_colors.dart`), never the phone's wallpaper colours.
class AppTheme {
  static ThemeData get light => _build(
        colorScheme: tokens.AppColors.light,
        surface: tokens.AppColors.light.surfaceContainerLowest,
        nav: const _NavColors(
          background: AppColors.navBackgroundLight,
          indicator: AppColors.navIndicatorLight,
          selectedIcon: AppColors.navSelectedIconLight,
          selectedLabel: AppColors.navSelectedLabelLight,
          unselected: AppColors.navUnselectedLight,
        ),
        components: AppComponentColors.light,
        roundedElevatedButtons: true,
      );

  static ThemeData get dark => _build(
        colorScheme: tokens.AppColors.dark,
        surface: tokens.AppColors.dark.surfaceContainerLow,
        nav: const _NavColors(
          background: AppColors.navBackgroundDark,
          indicator: AppColors.navIndicatorDark,
          selectedIcon: AppColors.navSelectedIconDark,
          selectedLabel: AppColors.navSelectedLabelDark,
          unselected: AppColors.navUnselectedDark,
        ),
        components: AppComponentColors.dark,
        roundedElevatedButtons: false,
      );

  static ThemeData _build({
    required ColorScheme colorScheme,

    /// Cards, sheets, dialogs and menus.
    required Color surface,
    required _NavColors nav,
    required AppComponentColors components,
    // Only the light theme ever had this button shape; dark keeps defaults.
    required bool roundedElevatedButtons,
  }) {
    final page = colorScheme.surface;
    return ThemeData(
      useMaterial3: true,
      fontFamilyFallback: AppFonts.fallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: page,
      extensions: [components],
      cardTheme:
          CardThemeData(color: surface, surfaceTintColor: Colors.transparent),
      dialogTheme: DialogThemeData(
          backgroundColor: surface, surfaceTintColor: Colors.transparent),
      bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: surface, surfaceTintColor: Colors.transparent),
      popupMenuTheme: PopupMenuThemeData(
          color: surface, surfaceTintColor: Colors.transparent),
      datePickerTheme: DatePickerThemeData(
          backgroundColor: surface, surfaceTintColor: Colors.transparent),
      timePickerTheme: TimePickerThemeData(backgroundColor: surface),

      // Bottom navigation: colors live here, not in main.dart.
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: nav.background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: nav.indicator,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? nav.selectedIcon
                : nav.unselected,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? nav.selectedLabel : nav.unselected,
          );
        }),
      ),

      // AppBar blends into the page: same background, no shadow, and no
      // Material 3 tint/elevation when content scrolls underneath.
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),

      elevatedButtonTheme: roundedElevatedButtons
          ? ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            )
          : null,
    );
  }
}

class _NavColors {
  final Color background;
  final Color indicator;
  final Color selectedIcon;
  final Color selectedLabel;
  final Color unselected;

  const _NavColors({
    required this.background,
    required this.indicator,
    required this.selectedIcon,
    required this.selectedLabel,
    required this.unselected,
  });
}
