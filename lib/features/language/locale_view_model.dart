import 'package:flutter/widgets.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:kltheguide/services/locale_service.dart';

/// The app's language: the one [chosen] in Settings, or the phone's when
/// it is supported, else English. Registered above `MaterialApp`, so a
/// change shows at once everywhere.
class LocaleViewModel extends ChangeNotifier with WidgetsBindingObserver {
  LocaleViewModel({AppLanguage? chosen}) : _chosen = chosen {
    WidgetsBinding.instance.addObserver(this);
    _resolve();
  }

  /// With the language saved on this device.
  static Future<LocaleViewModel> load() async =>
      LocaleViewModel(chosen: await LocaleService.load());

  AppLanguage? _chosen;
  late AppLanguage _language;

  /// Null: "System default".
  AppLanguage? get chosen => _chosen;

  /// The language shown now.
  AppLanguage get language => _language;

  /// What "System default" gives on this phone.
  static AppLanguage get systemLanguage => languageForCode(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode);

  /// Changes the language at once and saves it; null for "System default".
  Future<void> choose(AppLanguage? language) async {
    if (language?.code == _chosen?.code) return;
    _chosen = language;
    _resolve();
    notifyListeners();
    await LocaleService.save(language);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (_chosen != null) return;
    final before = _language;
    _resolve();
    if (_language.code != before.code) notifyListeners();
  }

  void _resolve() {
    _language = _chosen ?? systemLanguage;
    CurrentLanguage.code = _language.code;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
