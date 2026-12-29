import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/features/passport/widgets/passport_tabs.dart';
import 'package:kltheguide/l10n/category_names.dart';
import 'package:kltheguide/l10n/l10n.dart';

void main() {
  /// What the server sends for partners, vouchers, quiz and events now, and
  /// what the admin is likely to add.
  const serverCategories = [
    'Activity', 'Attraction', 'Café', 'Culture', 'Festival', 'Food', //
    'Getting Around', 'Hotel', 'KL Heritage', 'Landmarks', 'Language',
    'Market', 'Music', 'Nature', 'Nightlife', 'Restaurant', 'Shopping',
    'Spa', 'Sports', 'Workshop',
  ];

  test('every server category has a label', () {
    // Russian writes them all in its own letters, so a key that has fallen
    // through shows as Latin.
    final ru = lookupAppLocalizations(const Locale('ru'));
    for (final category in serverCategories) {
      expect(categoryName(ru, category), matches(RegExp('[а-яА-Я]')),
          reason: category);
    }
  });

  test('English shows the key itself', () {
    final en = lookupAppLocalizations(const Locale('en'));
    for (final category in serverCategories) {
      expect(categoryName(en, category), category);
    }
  });

  test('heritage takes the city from AppConfig; unknown shows the key', () {
    final ms = lookupAppLocalizations(const Locale('ms'));
    expect(categoryName(ms, 'KL Heritage'), 'Warisan ${AppConfig.cityShort}');
    expect(categoryName(ms, 'Dining'), 'Dining');
  });

  testWidgets('badge chips show labels but filter by the English key',
      (tester) async {
    String? picked;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ms'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BadgeCategoryChips(
          categories: const ['Café', 'Food'],
          selected: null,
          onSelected: (value) => picked = value,
        ),
      ),
    ));
    expect(find.text('Food'), findsNothing);
    await tester.tap(find.text('Makanan'));
    expect(picked, 'Food');
  });
}
