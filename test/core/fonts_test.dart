import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/font_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the bundled fonts are declared, with their licences', () async {
    final manifest = await rootBundle.loadString('FontManifest.json');
    expect(manifest, contains('"${AppFonts.sans}"'));
    expect(manifest, contains('"${AppFonts.mono}"'));

    registerFontLicenses();
    final licenses = await LicenseRegistry.licenses.toList();
    for (final font in ['Plus Jakarta Sans', 'JetBrains Mono']) {
      final entry = licenses.singleWhere((l) => l.packages.contains(font));
      final text = entry.paragraphs.map((p) => p.text).join('\n');
      expect(text, contains('Copyright 2020 The $font Project Authors'));
      expect(text, contains('SIL OPEN FONT LICENSE Version 1.1'));
    }
  });
}
