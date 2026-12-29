import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/profile/widgets/profile_widgets.dart';
import 'package:kltheguide/features/settings/delete_account_page.dart';
import 'package:kltheguide/features/settings/settings_view_model.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:kltheguide/features/language/language_page.dart';
import 'package:kltheguide/features/language/locale_view_model.dart';
import 'package:provider/provider.dart';

/// Settings, opened from the Profile's "Settings" row (guests too):
/// language, privacy (UMP ad consent), push notifications, promotional
/// popups, open-source licences, and "Delete account" (members only). Dark mode is
/// on the Profile page.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  /// In the current tab: the bottom bar stays.
  static Route<void> route() => AppPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => const SettingsPage(),
      );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          SettingsViewModel(settings: context.read())..load(),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  Future<void> _privacy(BuildContext context) async {
    final s = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final shown = await context.read<SettingsViewModel>().showPrivacyOptions();
    if (!shown) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(s.profilePrivacyNotNeeded),
        ));
    }
  }

  Future<void> _licences(BuildContext context) async {
    final version = await context.read<SettingsViewModel>().appVersion();
    if (!context.mounted) return;
    showLicensePage(
      context: context,
      applicationName: AppConfig.appName,
      applicationVersion: version,
      applicationIcon: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Image.asset(BrandConfig.logo, width: 72, height: 72),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final vm = context.watch<SettingsViewModel>();
    final isMember =
        context.select<AuthViewModel, bool>((auth) => auth.isAuthenticated);
    final locale = context.watch<LocaleViewModel>();

    Widget switchRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) =>
        ProfileListRow(
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: vm.loaded ? () => onChanged(!value) : null,
          trailing: Switch(
            value: value,
            onChanged: vm.loaded ? onChanged : null,
          ),
        );

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        bottom: false, // scrolls behind the dock
        child: Column(
          children: [
            ProfileTopBar(title: s.settings),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.lg,
                    AppSpacing.page,
                    AppSpacing.section + MediaQuery.paddingOf(context).bottom),
                children: [
                  ProfileListCard(children: [
                    ProfileListRow(
                      icon: Icons.language,
                      title: s.language,
                      subtitle: locale.chosen == null
                          ? '${s.languageSystem} · ${locale.language.nativeName}'
                          : locale.language.nativeName,
                      onTap: () =>
                          Navigator.of(context).push(LanguagePage.route()),
                    ),
                    ProfileListRow(
                      icon: Icons.privacy_tip_outlined,
                      title: s.profilePrivacy,
                      subtitle: s.profilePrivacyHint,
                      onTap: () => _privacy(context),
                    ),
                    switchRow(
                      icon: Icons.campaign_outlined,
                      title: s.pushNotification,
                      subtitle: s.getAlertForNew,
                      value: vm.pushNotifications,
                      onChanged: vm.setPushNotifications,
                    ),
                    // Still read at launch (promo / e-book popups): without
                    // this switch, popups turned off could not come back.
                    switchRow(
                      icon: Icons.notifications_outlined,
                      title: s.promotionalPopups,
                      subtitle: s.showAdsAndVoucher,
                      value: vm.promoPopups,
                      onChanged: vm.setPromoPopups,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.xl),
                  ProfileListCard(children: [
                    ProfileListRow(
                      icon: Icons.description_outlined,
                      title: s.settingsLicences,
                      onTap: () => _licences(context),
                    ),
                  ]),
                  if (isMember) ...[
                    const SizedBox(height: AppSpacing.xl),
                    ProfileListCard(children: [
                      ProfileListRow(
                        icon: Icons.person_remove_outlined,
                        iconColor: c.error,
                        title: s.profileDeleteAccount,
                        onTap: () => Navigator.of(context)
                            .push(DeleteAccountPage.route()),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
