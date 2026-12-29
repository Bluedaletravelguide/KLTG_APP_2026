import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/basket_checkout_page.dart';
import 'package:kltheguide/basket_page.dart';
import 'package:kltheguide/bookmarks_page.dart';
import 'package:kltheguide/contact_us.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_states.dart';
import 'package:kltheguide/features/language/language_page.dart';
import 'package:kltheguide/features/language/locale_view_model.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/widgets/shell_bottom_bar.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:kltheguide/services/book_basket_service.dart';
import 'package:kltheguide/travel_buddy_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _item = BasketItem(
  id: '1',
  title: 'The Guide, a quite long book title for a small phone',
  imageUrl: '',
  category: 'OtherBooks',
  stockQuantity: 5,
  unitPrice: 159.9,
  quantity: 2,
);

/// No clipped or overflowing text on a small phone with large text, in the
/// languages with the longest words and in those with other scripts.
void main() {
  final pages = <String, Widget Function()>{
    'dock': () => Scaffold(
          bottomNavigationBar:
              ShellBottomBar(currentTab: ShellTab.home, onSelected: (_) {}),
        ),
    'language': () => const LanguagePage(),
    'checkout': () => const BasketCheckoutPage(items: [_item]),
    'basket': () => const BasketPage(),
    'saved': () => const BookmarkPage(),
    'contact': () => const ContactUsPage(),
    'e-book error': () => Scaffold(body: EbookErrorView(onRetry: () {})),
    'Travel Buddy': () => const TravelBuddyPage(),
  };

  // The real letter widths; the test font's letters are all squares. Scripts
  // the app's fonts lack (Tamil, Thai, Chinese) still get those squares.
  setUpAll(() async {
    final fonts = [
      for (final f in Directory('assets/fonts').listSync().whereType<File>())
        if (f.path.contains('PlusJakartaSans')) f.readAsBytesSync(),
    ];
    for (final family in ['PlusJakartaSans', 'Roboto', 'Raleway']) {
      final loader = FontLoader(family);
      for (final bytes in fonts) {
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final code in const ['en', 'ru', 'fr', 'es', 'ta', 'zh', 'th']) {
    for (final page in pages.entries) {
      testWidgets('$code: ${page.key}', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final locale = LocaleViewModel(chosen: languageForCode(code));
        addTearDown(() => CurrentLanguage.code = 'en');
        addTearDown(locale.dispose);
        await tester.pumpWidget(ChangeNotifierProvider.value(
          value: locale,
          child: MaterialApp(
            locale: Locale(code),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: page.value(),
          ),
        ));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        // Down to the end of the page.
        final list = find.byType(Scrollable);
        for (var i = 0; i < 6 && list.evaluate().isNotEmpty; i++) {
          await tester.drag(list.first, const Offset(0, -500),
              warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
