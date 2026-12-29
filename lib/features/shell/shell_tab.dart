import 'package:kltheguide/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The five bottom-navigation tabs, in dock order. Always refer to a tab by
/// name (`ShellTab.maps`), never by its position.
enum ShellTab {
  home(Icons.home_outlined, Icons.home),
  explore(Icons.explore_outlined, Icons.explore),

  /// The raised medallion in the centre of the dock.
  passport(Icons.approval_outlined, Icons.approval),
  maps(Icons.map_outlined, Icons.map),
  ebook(Icons.menu_book_outlined, Icons.menu_book);

  const ShellTab(this.icon, this.selectedIcon);

  /// The dock label, in the app's language.
  String label(AppLocalizations l) => switch (this) {
        home => l.tabHome,
        explore => l.tabExplore,
        passport => l.tabPassport,
        maps => l.tabMaps,
        ebook => l.tabEbook,
      };

  final IconData icon;
  final IconData selectedIcon;

  /// Name of the tab's root route, which is also its analytics screen name.
  String get routeName => '/$name';
}
