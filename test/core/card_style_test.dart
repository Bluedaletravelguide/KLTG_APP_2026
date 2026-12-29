import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_theme.dart';

void main() {
  test('page background: blue-grey in light mode, unchanged in dark', () {
    expect(AppColors.light.surface, const Color(0xFFEEF1F7));
    expect(AppColors.light.surfaceContainerLowest, const Color(0xFFFFFFFF));
    expect(AppColors.dark.surface, const Color(0xFF111416));
  });

  for (final brightness in Brightness.values) {
    testWidgets('card shadow: ${brightness.name}', (tester) async {
      late List<BoxShadow> shadow;
      await tester.pumpWidget(Theme(
        data: ThemeData(brightness: brightness),
        child: Builder(builder: (context) {
          shadow = context.cardShadow;
          return const SizedBox();
        }),
      ));
      final dark = brightness == Brightness.dark;
      expect(shadow, dark ? AppShadows.cardDark : AppShadows.cardLight);
      // Blurred shadow in light mode only; the outline in both.
      expect(shadow.any((s) => s.blurRadius > 0), !dark);
      expect(shadow.last.spreadRadius, 1);
    });
  }
}
