import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/features/explore/explore_category.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/home/widgets/home_sections.dart';
import 'package:kltheguide/features/home/widgets/passport_card.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/widgets/shell_bottom_bar.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// A 320 px phone with the real fonts, up to double text size.
void main() {
  setUpAll(() async {
    for (final (family, files) in [
      (AppFonts.sans, ['Regular', 'SemiBold', 'Bold', 'ExtraBold']),
      (AppFonts.mono, ['SemiBold', 'Bold']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final bytes = File('assets/fonts/$family-$file.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('Home passport card and bottom bar fit at ${scale}x',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: PassportCard.member(
            summary:
                const PassportSummary(points: 12450, stamps: 8, quizDaysPlayed: 1),
            onOpen: () {},
          ),
          bottomNavigationBar:
              ShellBottomBar(currentTab: ShellTab.passport, onSelected: (_) {}),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('1/7'), findsOneWidget);
      expect(find.text('12450 pts'), findsOneWidget);
    });
  }

  for (final (width, scale) in [
    for (final width in [320.0, 360.0, 412.0, 800.0])
      for (final scale in [1.0, 1.3, 2.0]) (width, scale),
  ]) {
    testWidgets('category tiles: one height, full labels (${width}px, ${scale}x)',
        (tester) async {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: HomeCategoryGrid(onOpen: (_) {})),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final cards = find.byType(HomeCard);
      expect(cards, findsNWidgets(ExploreCategory.values.length));
      expect(
          {for (final e in cards.evaluate()) (e.size!.width, e.size!.height)},
          hasLength(1));
      final labels = tester.renderObjectList<RenderParagraph>(find.descendant(
          of: cards,
          matching: find.byWidgetPredicate(
              (w) => w is RichText && w.maxLines == 2)));
      expect(labels, hasLength(ExploreCategory.values.length));
      for (final label in labels) {
        expect(label.didExceedMaxLines, isFalse);
      }
    });
  }

  testWidgets('AppPageRoute gives buttons and dialogs the design font',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, home: Text('home')));
    tester.state<NavigatorState>(find.byType(Navigator)).push(AppPageRoute(
        builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const AlertDialog(title: Text('dialog'))),
            child: const Text('open'))));
    await tester.pumpAndSettle();
    String? font(String text) => tester
        .widget<RichText>(find.descendant(
            of: find.text(text), matching: find.byType(RichText)))
        .text
        .style
        ?.fontFamily;
    expect(font('open'), AppFonts.sans);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(font('dialog'), AppFonts.sans);
  });
}
