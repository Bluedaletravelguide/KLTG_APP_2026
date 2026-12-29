import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/language/locale_view_model.dart';
import 'package:kltheguide/features/profile/widgets/profile_widgets.dart';
import 'package:kltheguide/l10n/app_languages.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// The language picker, opened from Settings (guests and members) and the
/// first-launch page: "System default", then every language by its own
/// name with the English name under it. A tap applies at once, all over
/// the app, and the page stays open so the change can be seen.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  static Route<void> route() =>
      AppPageRoute(builder: (_) => const LanguagePage());

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final c = context.tokenColors;
    final vm = context.watch<LocaleViewModel>();

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        bottom: false, // scrolls behind the dock
        child: Column(
          children: [
            ProfileTopBar(title: s.language),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.lg,
                    AppSpacing.page,
                    AppSpacing.section + MediaQuery.paddingOf(context).bottom),
                children: [
                  ProfileListCard(children: [
                    _LanguageRow(
                      name: s.languageSystem,
                      detail: LocaleViewModel.systemLanguage.nativeName,
                      selected: vm.chosen == null,
                      onTap: () => vm.choose(null),
                    ),
                    for (final language in kAppLanguages)
                      _LanguageRow(
                        name: language.nativeName,
                        detail: language.englishName,
                        selected: vm.chosen?.code == language.code,
                        onTap: () => vm.choose(language),
                      ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.name,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: text.titleMedium?.copyWith(
                              color: c.onSurface,
                              fontWeight: FontWeight.w700)),
                      Text(detail,
                          style: text.bodySmall
                              ?.copyWith(color: c.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.check, color: c.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
