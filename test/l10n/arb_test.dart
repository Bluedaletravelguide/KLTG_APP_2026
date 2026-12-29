import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// Checks on the translation files. Adding a language = one ARB file and
/// one entry in `kAppLanguages`; these tests fail when either is missing.
void main() {
  final files = {
    for (final f in Directory('lib/l10n').listSync().whereType<File>())
      if (RegExp(r'app_(\w+)\.arb$').firstMatch(f.path) case final m?)
        m.group(1)!: json.decode(f.readAsStringSync()) as Map<String, dynamic>,
  };
  Map<String, String> texts(String code) => {
        for (final e in files[code]!.entries)
          if (!e.key.startsWith('@')) e.key: e.value as String,
      };
  Set<String> placeholders(String text) => {
        for (final m in RegExp(r'\{(\w+)(?=[,}])').allMatches(text))
          m.group(1)!,
      };
  final english = texts('en');

  test('every language has a file and every file a language', () {
    expect(files.keys.toSet(), {for (final l in kAppLanguages) l.code});
    expect(AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
        files.keys.toSet());
  });

  for (final code in files.keys.where((c) => c != 'en')) {
    test('$code: has every key, with the same placeholders', () {
      final other = texts(code);
      expect(english.keys.where((k) => !other.containsKey(k)), isEmpty,
          reason: 'keys of app_en.arb missing in app_$code.arb');
      expect(other.keys.where((k) => !english.containsKey(k)), isEmpty,
          reason: 'keys of app_$code.arb that app_en.arb does not have');
      expect([
        for (final key in english.keys)
          if (!setEquals(
              placeholders(english[key]!), placeholders(other[key] ?? '')))
            key,
      ], isEmpty, reason: 'keys with other placeholders than in English');
      expect([
        for (final e in other.entries)
          if (e.value.trim().isEmpty || e.value.contains('??')) e.key,
      ], isEmpty, reason: 'empty or broken texts');
    });
  }

  test('no text has the city or the brand baked in', () {
    // Names of a train, a bus and a station, not of our city or app.
    final names = RegExp(r'KL Sentral|RapidKL|(bus )?Rapid KL|KL Monorail');
    // City guide texts about the KL Monorail itself.
    const about = {'klMonorailTitle', 'klMonorailDescription'};
    final brand = RegExp(r'\bKL\b|KLTG|Kuala Lumpur|吉隆坡|กัวลาลัมเปอร์|กรุงเทพ|'
        r'கோலாலம்பூர்|कुआलालंपुर|Куала-Лумпур');
    for (final code in files.keys) {
      expect([
        for (final e in texts(code).entries)
          if (!about.contains(e.key) &&
              brand.hasMatch(e.value.replaceAll(names, '')))
            '$code ${e.key}',
      ], isEmpty);
    }
  });

  test('Material and Cupertino speak every language', () async {
    for (final language in kAppLanguages) {
      final locale = language.locale;
      expect(GlobalMaterialLocalizations.delegate.isSupported(locale), isTrue,
          reason: 'Material: ${language.code}');
      expect(GlobalCupertinoLocalizations.delegate.isSupported(locale), isTrue,
          reason: 'Cupertino: ${language.code}');
      expect(await GlobalMaterialLocalizations.delegate.load(locale),
          isA<MaterialLocalizations>());
      expect(await GlobalCupertinoLocalizations.delegate.load(locale),
          isA<CupertinoLocalizations>());
    }
  });

  test('plurals', () {
    String stamps(String code, int n) =>
        lookupAppLocalizations(Locale(code)).basketItems(n);
    expect(stamps('en', 1), '1 item');
    expect(stamps('en', 2), '2 items');
    expect(stamps('ru', 1), '1 товар');
    expect(stamps('ru', 3), '3 товара');
    expect(stamps('ru', 5), '5 товаров');
    expect(stamps('ru', 21), '21 товар');
  });
}

bool setEquals(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
