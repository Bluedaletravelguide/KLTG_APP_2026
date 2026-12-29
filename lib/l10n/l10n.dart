import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/l10n/generated/app_localizations.dart';

export 'package:kltheguide/l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  /// The app's texts in the current language.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The app's current language, for code without a [BuildContext]: API
/// calls and notifications. Kept up to date by `LocaleViewModel`; widgets
/// use [L10nContext.l10n] instead.
abstract final class CurrentLanguage {
  static String _code = kFallbackLanguage.code;

  static String get code => _code;

  static set code(String value) {
    _code = value;
    // Dates and numbers formatted without an explicit locale.
    Intl.defaultLocale = value;
  }

  static AppLocalizations get l10n => lookupAppLocalizations(Locale(_code));
}
