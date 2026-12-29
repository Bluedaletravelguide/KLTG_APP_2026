import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the bundled fonts' licences (SIL Open Font License 1.1) to
/// Flutter's list of open-source licences. The files are only read when
/// that list is opened.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in const [
      ('Plus Jakarta Sans', 'assets/fonts/PlusJakartaSans-OFL.txt'),
      ('JetBrains Mono', 'assets/fonts/JetBrainsMono-OFL.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks(
          [font], await rootBundle.loadString(file));
    }
  });
}
