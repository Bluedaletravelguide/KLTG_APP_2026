import 'package:shared_preferences/shared_preferences.dart';
import 'package:kltheguide/l10n/app_languages.dart';

/// The language chosen in Settings, saved on the device. Nothing saved
/// means "System default".
class LocaleService {
  static const _prefsKey = 'app_locale_code';

  /// Null: follow the phone's language.
  static Future<AppLanguage?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return supportedLanguage(prefs.getString(_prefsKey));
  }

  static Future<void> save(AppLanguage? language) async {
    final prefs = await SharedPreferences.getInstance();
    if (language == null) {
      await prefs.remove(_prefsKey);
    } else {
      await prefs.setString(_prefsKey, language.code);
    }
  }
}
