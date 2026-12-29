import 'package:kltheguide/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/widgets/dock_insets.dart';
import 'package:kltheguide/features/shell/widgets/shell_bottom_bar.dart';
import 'package:kltheguide/features/shell/widgets/travel_buddy_fab.dart';
import 'package:kltheguide/widgets/ad_overlap.dart';

void main() {
  /// The shell's layout around [page].
  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(360, 640),
    double textScale = 1,
    double safeBottom = 48,
    double keyboard = 0,
    Brightness brightness = Brightness.light,
    ShellTab initial = ShellTab.home,
    Widget page = const SizedBox.expand(),
    ValueChanged<ShellTab>? onSelected,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = FakeViewPadding(top: 30, bottom: safeBottom);
    tester.view.padding =
        FakeViewPadding(top: 30, bottom: keyboard > 0 ? 0 : safeBottom);
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    var current = initial;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(brightness: brightness),
      home: StatefulBuilder(
        builder: (context, setState) => Scaffold(
          extendBody: true,
          body: DockInsets(
            keyboardOpen: MediaQuery.viewInsetsOf(context).bottom > 0,
            theme: Theme.of(context),
            child: page,
          ),
          floatingActionButton: TravelBuddyFab(onPressed: () {}),
          bottomNavigationBar: AdCoveringBar(
            child: ShellBottomBar(
              currentTab: current,
              onSelected: (tab) {
                onSelected?.call(tab);
                setState(() => current = tab);
              },
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  final l10n = lookupAppLocalizations(const Locale('en'));
  String label(ShellTab tab) => tab.label(l10n);

  Finder tabButton(ShellTab tab) => find.ancestor(
      of: find.text(label(tab)), matching: find.byType(InkResponse));

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 2.0),
    (Size(412, 915), 1.0),
    (Size(800, 360), 1.0),
  ]) {
    testWidgets('fits, 48 dp targets, clear of the FAB ($size, ${scale}x)',
        (tester) async {
      await pump(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      final fab = tester.getRect(find.byType(TravelBuddyFab));
      for (final tab in ShellTab.values) {
        final rect = tester.getRect(tabButton(tab));
        expect(rect.width, greaterThanOrEqualTo(48));
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(rect.bottom, lessThanOrEqualTo(size.height - 48));
        expect(rect.overlaps(fab), isFalse);
      }
      // Passport is in the centre, raised above the others.
      final passport = tester.getRect(tabButton(ShellTab.passport));
      expect(passport.center.dx, moreOrLessEquals(size.width / 2));
      expect(passport.top,
          lessThan(tester.getRect(tabButton(ShellTab.home)).top - 16));
    });
  }

  testWidgets('taps select by tab, also on top of the medallion',
      (tester) async {
    final taps = <ShellTab>[];
    await pump(tester, onSelected: taps.add);
    for (final tab in ShellTab.values) {
      await tester.tap(find.text(label(tab)));
      await tester.pumpAndSettle();
    }
    expect(taps, ShellTab.values);
    final medallion = tester.getRect(tabButton(ShellTab.passport));
    await tester.tapAt(medallion.topCenter + const Offset(0, 6));
    expect(taps.last, ShellTab.passport);
  });

  testWidgets('touches beside the medallion reach the page', (tester) async {
    var taps = 0;
    await pump(tester,
        page: GestureDetector(
            behavior: HitTestBehavior.opaque, onTap: () => taps++));
    final dockTop = tester.getRect(find.byType(ShellBottomBar)).top;
    await tester.tapAt(Offset(40, dockTop + 6));
    expect(taps, 1);
  });

  testWidgets('announces each tab, its selected state and tap',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, initial: ShellTab.passport);
    for (final tab in ShellTab.values) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label(tab))),
        isSemantics(
          label: label(tab),
          isButton: true,
          isSelected: tab == ShellTab.passport,
          hasTapAction: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('dark mode uses the dark dock', (tester) async {
    await pump(tester, brightness: Brightness.dark);
    final colors = tester
        .widgetList<DecoratedBox>(find.descendant(
            of: find.byType(ShellBottomBar),
            matching: find.byType(DecoratedBox)))
        .map((box) => (box.decoration as BoxDecoration).color);
    expect(colors, contains(AppDockColors.dark.surface));
    expect(colors, contains(AppDockColors.dark.pill));
  });

  testWidgets('pages are padded by the dock; their own FAB sits above it',
      (tester) async {
    late double bottom;
    final page = Scaffold(
      body: Builder(builder: (context) {
        bottom = MediaQuery.paddingOf(context).bottom;
        return const SizedBox.expand();
      }),
      floatingActionButton: const SizedBox(key: Key('own'), width: 9, height: 9),
    );
    await pump(tester, page: page);
    final dock = tester.getRect(find.byType(ShellBottomBar));
    expect(bottom, moreOrLessEquals(dock.height));
    expect(tester.getRect(find.byKey(const Key('own'))).bottom,
        lessThanOrEqualTo(dock.top));

    // The dock is behind the keyboard: no gap above it.
    await pump(tester, page: page, keyboard: 300);
    expect(bottom, 0);
    expect(tester.getRect(find.byType(ShellBottomBar)).top,
        greaterThanOrEqualTo(640 - 300));
  });

  testWidgets('a banner scrolled under the dock counts as covered',
      (tester) async {
    final banner = GlobalKey();
    final registry = AdOverlapRegistry.instance;
    await pump(tester,
        page: ListView(padding: EdgeInsets.zero, children: [
          const SizedBox(height: 570),
          SizedBox(key: banner, height: 50),
          const SizedBox(height: 800),
        ]));
    expect(registry.isUnderBar(banner), isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(registry.isUnderBar(banner), isFalse);
  });
}
