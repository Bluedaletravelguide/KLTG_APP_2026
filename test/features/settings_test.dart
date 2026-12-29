import 'package:kltheguide/features/language/locale_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/font_licenses.dart';
import 'package:kltheguide/data/repositories/device_settings_repository.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/settings/settings_page.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

class _FakeSettings extends Fake implements DeviceSettingsRepository {
  String? version = '1.2.3';

  @override
  Future<String?> appVersion() async => version;

  @override
  Future<bool> promoPopups() async => true;

  @override
  Future<bool> pushNotifications() async => true;
}

class _FakeAuth extends Fake implements AuthViewModel {
  _FakeAuth(this.isAuthenticated);

  @override
  final bool isAuthenticated;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

void main() {
  setUpAll(registerFontLicenses);
  // Texts cached by one test never complete in the next one.
  setUp(rootBundle.clear);

  Future<void> open(WidgetTester tester,
      {required bool member, String? version = '1.2.3'}) async {
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<DeviceSettingsRepository>(
            create: (_) => _FakeSettings()..version = version),
        ListenableProvider<AuthViewModel>(create: (_) => _FakeAuth(member)),
        ChangeNotifierProvider(create: (_) => LocaleViewModel()),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: SettingsPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Delete account'), member ? findsOneWidget : findsNothing);
    await tester.tap(find.text('Open-source licences'));
    await tester.pump();
    // Reading the licence files is real work.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pumpAndSettle();
  }

  for (final member in [false, true]) {
    testWidgets('licences open for ${member ? 'members' : 'guests'}',
        (tester) async {
      await open(tester, member: member);
      expect(find.byType(LicensePage), findsOneWidget);
      expect(find.text(AppConfig.appName), findsWidgets);
      expect(find.text('1.2.3'), findsOneWidget);
      expect(find.image(const AssetImage(BrandConfig.logo)), findsOneWidget);
      await tester.scrollUntilVisible(find.text('JetBrains Mono'), 300,
          scrollable: find.byType(Scrollable).last);
      await tester.scrollUntilVisible(find.text('Plus Jakarta Sans'), 300,
          scrollable: find.byType(Scrollable).last);
    });
  }

  testWidgets('version unknown: the licences still open', (tester) async {
    await open(tester, member: false, version: null);
    expect(find.byType(LicensePage), findsOneWidget);

    // And again, in the same session.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open-source licences'));
    await tester.pump();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('JetBrains Mono'), 300,
        scrollable: find.byType(Scrollable).last);
  });
}
