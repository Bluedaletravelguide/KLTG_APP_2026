import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:kltheguide/services/trip_planner_service.dart';
import 'package:kltheguide/widgets/content_card.dart';
import 'package:kltheguide/widgets/location_detail_row.dart';
import 'package:kltheguide/widgets/place_list_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester, PlaceItem item,
    {String? tripCategory}) async {
  await tester.pumpWidget(MaterialApp(
    supportedLocales: S.delegate.supportedLocales,
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: PlaceListView(items: [item], tripCategory: tripCategory)),
  ));
  await tester.pump();
}

const _image = 'https://example.com/image.jpg';

void main() {
  testWidgets('uses the Historical Sites card layout', (tester) async {
    await _pump(tester, const PlaceItem(title: 'A', imageUrl: _image));
    final card = tester.widget<ContentCard>(find.byType(ContentCard));
    expect(card.borderRadius, 16);
    expect(card.contentPadding, const EdgeInsets.all(14));
    expect(card.imageHeight, 320); // 800 wide test screen * 0.5, clamped
    expect(find.text('01'), findsOneWidget);
    expect(find.text('-END-'), findsOneWidget);
  });

  testWidgets('empty and "null" fields leave no boxes', (tester) async {
    await _pump(
        tester,
        const PlaceItem(
            title: 'A', imageUrl: _image, location: 'null', hours: ' '));
    expect(find.byType(LocationDetailRow), findsNothing);
    expect(tester.widget<ContentCard>(find.byType(ContentCard)).footer, isNull);
  });

  testWidgets('shows cleaned fields in order', (tester) async {
    await _pump(
        tester,
        const PlaceItem(
          title: 'KL&#039;s Park ',
          imageUrl: _image,
          description: 'Trees &amp; lakes',
          location: 'Jalan 1',
          hours: '9am &amp; 5pm',
          phone: '03-1234',
          website: 'https://x.com',
        ));
    final tops = [
      "KL's Park",
      'Trees & lakes',
      'Jalan 1',
      '9am & 5pm',
      '03-1234',
      'https://x.com',
    ].map((t) => tester.getTopLeft(find.text(t)).dy).toList();
    expect(tops, [...tops]..sort());
  });

  testWidgets('a map link in the address field is never shown', (tester) async {
    await _pump(
        tester,
        const PlaceItem(
            title: 'A', imageUrl: _image, location: 'https://goo.gl/maps/x'));
    expect(find.text('Open in Maps'), findsOneWidget);
    expect(find.textContaining('goo.gl'), findsNothing);
  });

  testWidgets('"Read more" expands in place without the card tap',
      (tester) async {
    var taps = 0;
    await _pump(
        tester,
        PlaceItem(
            title: 'A',
            imageUrl: _image,
            description: 'Long text. ' * 100,
            onTap: () => taps++));
    final readMore = find.byType(TextButton);
    final collapsed = tester.getSize(find.byType(ContentCard)).height;
    await tester.ensureVisible(readMore);
    await tester.tap(readMore);
    await tester.pump();
    expect(taps, 0);
    expect(tester.getSize(find.byType(ContentCard)).height,
        greaterThan(collapsed));
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pump();
    await tester.tap(find.text('A'));
    expect(taps, 1);
  });

  testWidgets('Share and Add to Trip only show with a trip category',
      (tester) async {
    const item = PlaceItem(title: 'A', imageUrl: _image);
    await _pump(tester, item);
    expect(find.byTooltip('Share this place'), findsNothing);
    expect(find.text('Add to Trip'), findsNothing);
    await _pump(tester, item, tripCategory: 'Shop');
    expect(find.byTooltip('Share this place'), findsOneWidget);
    expect(find.text('Add to Trip'), findsOneWidget);
  });

  testWidgets('showAddToTrip: false hides only Add to Trip', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: [S.delegate],
      home: Scaffold(
        body: PlaceListView(
          items: [PlaceItem(title: 'A', imageUrl: _image)],
          tripCategory: 'Shop',
          showAddToTrip: false,
        ),
      ),
    ));
    await tester.pump();
    expect(find.byTooltip('Share this place'), findsOneWidget);
    expect(find.text('Add to Trip'), findsNothing);
  });

  testWidgets('Add to Trip saves the raw title', (tester) async {
    SharedPreferences.setMockInitialValues({});
    TripPlannerService.resetForTesting();
    await _pump(tester, const PlaceItem(title: 'A &amp; B ', imageUrl: _image),
        tripCategory: 'Shop');
    await tester.ensureVisible(find.text('Add to Trip'));
    await tester.tap(find.text('Add to Trip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(TripPlannerService.days.value.single.items.single.dedupeKey,
        'Shop|A &amp; B ');
  });
}
