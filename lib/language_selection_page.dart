import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_theme.dart' show ThemeContextX;
import 'package:kltheguide/l10n/l10n.dart';
import 'package:kltheguide/home_page_v2.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/features/language/locale_view_model.dart';
import 'package:provider/provider.dart';
import 'widgets/content_safe_area.dart';

class LanguageSelectionPage extends StatelessWidget {
  const LanguageSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentCode = Localizations.localeOf(context).languageCode;
    final palette = HomePalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.accent),
        title: Text(
          AppLocalizations.of(context).pickALanguage,
          style: TextStyle(
            fontFamily: 'Raleway',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: ContentSafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(20),
            boxShadow: context.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: ListView.separated(
            itemCount: kAppLanguages.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: palette.textSecondary.withValues(alpha: 0.15),
            ),
            itemBuilder: (context, index) {
              final language = kAppLanguages[index];
              final isSelected = language.code == currentCode;

              return ListTile(

                title: Text(
                  language.nativeName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                subtitle: language.nativeName == language.englishName
                    ? null
                    : Text(
                        language.englishName,
                        style: TextStyle(color: palette.textSecondary),
                      ),
                trailing:
                    isSelected ? Icon(Icons.check_circle, color: palette.accent) : null,
                selected: isSelected,
                selectedTileColor: palette.accent.withValues(alpha: 0.1),
                onTap: () {
                  context.read<LocaleViewModel>().choose(language);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.white),
                          const SizedBox(width: 12),
                          Text(language.nativeName),
                        ],
                      ),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      backgroundColor: palette.accent,
                    ),
                  );

                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
      )),
    );
  }
}
