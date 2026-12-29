import 'package:flutter/widgets.dart';

/// Every language the app offers, in the order of the language picker.
///
/// To add a language: add `lib/l10n/app_<code>.arb` and an entry here (and
/// the reverse to remove one). `test/l10n/arb_test.dart` checks that the
/// two match and that no text is missing.
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.englishName,
    required this.nativeName,
  });

  final String code;
  final String englishName;
  final String nativeName;

  Locale get locale => Locale(code);
}

/// Used when the phone's language isn't supported.
const kFallbackLanguage =
    AppLanguage(code: 'en', englishName: 'English', nativeName: 'English');

const List<AppLanguage> kAppLanguages = [
  kFallbackLanguage,
  AppLanguage(code: 'ms', englishName: 'Malay', nativeName: 'Bahasa Malaysia'),
  AppLanguage(
      code: 'zh', englishName: 'Simplified Chinese', nativeName: '简体中文'),
  AppLanguage(code: 'ta', englishName: 'Tamil', nativeName: 'தமிழ்'),
  AppLanguage(code: 'hi', englishName: 'Hindi', nativeName: 'हिन्दी'),
  AppLanguage(code: 'th', englishName: 'Thai', nativeName: 'ไทย'),
  AppLanguage(code: 'fil', englishName: 'Filipino', nativeName: 'Filipino'),
  AppLanguage(
      code: 'id', englishName: 'Indonesian', nativeName: 'Bahasa Indonesia'),
  AppLanguage(code: 'es', englishName: 'Spanish', nativeName: 'Español'),
  AppLanguage(code: 'pt', englishName: 'Portuguese', nativeName: 'Português'),
  AppLanguage(code: 'fr', englishName: 'French', nativeName: 'Français'),
  AppLanguage(code: 'ru', englishName: 'Russian', nativeName: 'Русский'),
];

/// The supported language with [code]; null when there is none.
AppLanguage? supportedLanguage(String? code) {
  // Android's older code for Filipino.
  final wanted = code == 'tl' ? 'fil' : code;
  for (final language in kAppLanguages) {
    if (language.code == wanted) return language;
  }
  return null;
}

AppLanguage languageForCode(String? code) =>
    supportedLanguage(code) ?? kFallbackLanguage;
