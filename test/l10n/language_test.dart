import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/features/language/language_page.dart';
import 'package:kltheguide/features/language/locale_view_model.dart';
import 'package:kltheguide/l10n/app_formats.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() {
    binding.platformDispatcher.clearAllTestValues();
    CurrentLanguage.code = 'en';
  });
  void phone(String code) {
    binding.platformDispatcher.localeTestValue = Locale(code);
    binding.platformDispatcher.localesTestValue = [Locale(code)];
  }

  group('LocaleViewModel', () {
    test('System default follows the phone, else English', () async {
      phone('ta');
      final vm = await LocaleViewModel.load();
      addTearDown(vm.dispose);
      expect(vm.chosen, isNull);
      expect(vm.language.code, 'ta');
      expect(CurrentLanguage.code, 'ta');

      phone('de');
      vm.didChangeLocales([const Locale('de')]);
      expect(vm.language.code, 'en');
      expect(CurrentLanguage.code, 'en');
    });

    test('a choice wins, is saved, and can go back to the phone', () async {
      phone('fr');
      final vm = await LocaleViewModel.load();
      addTearDown(vm.dispose);
      await vm.choose(languageForCode('ru'));
      expect(vm.language.code, 'ru');

      final again = await LocaleViewModel.load();
      addTearDown(again.dispose);
      expect(again.chosen?.code, 'ru');

      await again.choose(null);
      expect(again.language.code, 'fr');
      final last = await LocaleViewModel.load();
      addTearDown(last.dispose);
      expect(last.chosen, isNull);
    });
  });

  testWidgets('the picker applies a language at once', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    phone('en');
    final vm = LocaleViewModel();
    addTearDown(vm.dispose);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: vm,
      child: Builder(
        builder: (context) => MaterialApp(
          locale: context.watch<LocaleViewModel>().language.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const LanguagePage(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('System default'), findsOneWidget);
    for (final language in kAppLanguages) {
      expect(find.text(language.nativeName), findsWidgets);
    }
    await tester.tap(find.text(languageForCode('ms').nativeName).first);
    await tester.pumpAndSettle();
    expect(find.text('Lalai sistem'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  test('every backend request carries the language', () async {
    CurrentLanguage.code = 'zh';
    late http.Request sent;
    final client = ApiClient(
      httpClient: MockClient((request) async {
        sent = request;
        return http.Response('{}', 200);
      }),
    );
    await client.postRaw({'appSiteInfo': '1'});
    expect(sent.bodyFields, {'appSiteInfo': '1', 'lang': 'zh'});
    expect(sent.headers['Accept-Language'], 'zh');
  });

  group('AppFormats', () {
    AppLocalizations l(String code) => lookupAppLocalizations(Locale(code));
    test('dates and weekdays come from the locale', () {
      final date = DateTime(2027, 1, 22);
      expect(AppFormats.date(l('en'), date), '22 Jan 2027');
      expect(AppFormats.date(l('zh'), date), '2027年1月22日');
      expect(AppFormats.weekday(l('en'), 1), 'Mon');
      expect(AppFormats.weekday(l('ru'), 7).toLowerCase(), 'вс');
      for (final language in kAppLanguages) {
        final texts = l(language.code);
        expect(AppFormats.date(texts, date), isNotEmpty);
        expect({for (var d = 1; d <= 7; d++) AppFormats.weekday(texts, d)},
            hasLength(7),
            reason: language.code);
      }
    });
    test('money', () => expect(AppFormats.money(17.9), 'RM 17.90'));
  });
}
