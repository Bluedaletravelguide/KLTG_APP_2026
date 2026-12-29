import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/core/theme/app_colors.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/repositories/points_repository.dart';
import 'package:kltheguide/data/repositories/stamp_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/device_location_service.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/passport/passport_page.dart';
import 'package:kltheguide/features/passport/passport_view_model.dart';
import 'package:kltheguide/features/passport/points_view_model.dart';
import 'package:kltheguide/features/passport/stamp_count_view_model.dart';
import 'package:kltheguide/features/passport/widgets/partner_badge.dart';
import 'package:kltheguide/features/passport/widgets/partner_card.dart';
import 'package:kltheguide/features/passport/widgets/stamp_badge.dart';
import 'package:kltheguide/features/passport/widgets/stamp_card.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_celebration.dart';
import 'package:kltheguide/features/passport/widgets/passport_header.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
import 'package:kltheguide/features/shell/widgets/shell_bottom_bar.dart';
import 'package:kltheguide/features/shell/widgets/travel_buddy_fab.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _member = Member(
  displayName: 'Aisyah Rahman',
  firstName: 'Aisyah',
  initials: 'A',
  email: 'a@example.com',
  picture: '',
  profileCompleted: true,
  ageGroup: '',
  country: '',
  state: '',
  interests: [],
  newsletterOptIn: false,
  hasNewNews: false,
);

class _FakeAuthRepository extends Fake implements AuthRepository {
  final expired = StreamController<void>.broadcast();

  @override
  Stream<void> get sessionExpired => expired.stream;

  @override
  Future<Result<AuthSession>> loginWithGoogle() async =>
      const Result.ok(AuthSession(
          token: 't',
          member: _member,
          profileCompleted: true,
          showProfile: false));
}

class _FakeAnalytics extends Fake implements AnalyticsService {
  final List<String> events = [];

  @override
  Future<void> logPassportOpen({required bool isMember}) async =>
      events.add('open ${isMember ? 'member' : 'guest'}');

  @override
  Future<void> logStampDetailOpen(
          {required int landmarkId, required bool stamped}) async =>
      events.add('detail $landmarkId $stamped');

  @override
  Future<void> logCheckInAttempt({
    required int landmarkId,
    required bool success,
    required String reason,
  }) async =>
      events.add('attempt $landmarkId $success $reason');

  @override
  Future<void> logStampCollected(
          {required int landmarkId, required int points}) async =>
      events.add('stamp $landmarkId $points');

  @override
  Future<void> logPassportComplete({required int points}) async =>
      events.add('complete $points');

  @override
  Future<void> logBadgesTabOpen() async => events.add('badges');

  @override
  Future<void> logPartnerDetailOpen({required int partnerId}) async =>
      events.add('partner $partnerId');

  @override
  Future<void> logPartnerReviewOpen({required int partnerId}) async =>
      events.add('review $partnerId');

  @override
  Future<void> logBadgeEarned(
          {required int partnerId, required int points}) async =>
      events.add('badge $partnerId $points');

  @override
  Future<void> logScreenView(String screenName) async {}
}

class _FakeLocation implements DeviceLocationService {
  LocationAccess state = LocationAccess.granted;

  /// What the system prompt leads to.
  LocationAccess afterPrompt = LocationAccess.granted;
  bool approximate = false;
  LocationFix? fix = _at(3.1576);

  /// Holds the reading back until [stop] or completed.
  Completer<LocationFix?>? waiting;

  Completer<LocationFix?>? _reading;

  int prompts = 0;
  int reads = 0;
  int stopped = 0;
  int appSettings = 0;
  int locationSettings = 0;

  @override
  Future<LocationAccess> access({bool request = false}) async {
    if (request && state == LocationAccess.denied) {
      prompts++;
      state = afterPrompt;
    }
    // Android only reports "forever" in answer to a request.
    return !request && state == LocationAccess.deniedForever
        ? LocationAccess.denied
        : state;
  }

  @override
  Future<LocationFix?> current() async {
    reads++;
    if (waiting == null) return fix;
    _reading = waiting;
    return _reading!.future;
  }

  @override
  void stop() {
    final reading = _reading;
    if (reading == null || reading.isCompleted) return;
    stopped++;
    reading.complete(null);
  }

  @override
  Future<bool> isApproximateOnly() async => approximate;
  @override
  Future<void> openAppSettings() async => appSettings++;
  @override
  Future<void> openLocationSettings() async => locationSettings++;
}

LocationFix _at(double lat, {double accuracy = 8, bool mock = false}) =>
    LocationFix(lat: lat, lng: 101.7115, accuracyM: accuracy, isMock: mock);

/// Answers like `backend/app-api.php`: three places on one meridian.
class _Server {
  _Server([Map<int, String>? stamps]) : stamps = stamps ?? {};

  /// Landmark id -> stamped_at.
  final Map<int, String> stamps;
  bool bonusAwarded = false;

  /// As `partner_place_out`; [_partner] makes one.
  List<Map<String, Object?>> partners = [];
  final Map<int, String> badges = {};
  bool partnersFail = false;
  bool offline = false;
  bool rateLimited = false;
  int balance = 100;
  Completer<void>? hold;

  static const places = [
    (id: 1, name: 'Petronas Twin Towers', lat: 3.1576, color: '#1B1F5E'),
    (id: 2, name: 'KL Tower', lat: 3.1529, color: '#0F766E'),
    (id: 3, name: 'Dataran Merdeka', lat: 3.1200, color: null),
  ];

  /// 00:30 on 24 December in KL is still the 23rd in UTC.
  static const now = '2026-12-24T00:30:00+08:00';

  final List<Map<String, String>> requests = [];
  int count(String action) =>
      requests.where((r) => r.containsKey(action)).length;

  Map<String, Object?> _place(int i) => {
        'id': places[i].id,
        'name': places[i].name,
        'short_description': 'About ${places[i].name}.',
        'image': null,
        'stamp_image': null,
        'stamp_color': places[i].color,
        'lat': places[i].lat,
        'lng': 101.7115,
        'radius_m': 200,
      };

  Future<http.Response> handle(http.Request request) async {
    final f = request.bodyFields;
    requests.add(f);
    if (offline) throw http.ClientException('offline');
    if (f.containsKey('appPointsBalance')) {
      return _json({'ok': true, 'balance': balance});
    }
    if (f.containsKey('appStampPlacesPublic')) {
      return _json({
        'ok': true,
        'places': [for (var i = 0; i < 3; i++) _place(i)],
        'total': 3,
        'all_bonus': {'points': 100},
      });
    }
    if (f.containsKey('appStampPlaces')) {
      return _json({
        'ok': true,
        'places': [
          for (var i = 0; i < 3; i++)
            {
              ..._place(i),
              'stamped': stamps.containsKey(places[i].id),
              'stamped_at': stamps[places[i].id],
            },
        ],
        'collected': stamps.length,
        'total': 3,
        'all_bonus': {'points': 100, 'awarded': bonusAwarded},
      });
    }
    if (f.keys.any((key) => key.startsWith('appPartnerBadges'))) {
      if (partnersFail) return _fail('unavailable', 503);
      final member = f.containsKey('appPartnerBadges');
      return _json({
        'ok': true,
        'partners': [
          for (final p in partners)
            {
              ...p,
              if (member) 'collected': badges.containsKey(p['id']),
              if (member) 'collected_at': badges[p['id']],
            },
        ],
        if (member) 'collected': badges.length,
        'total': partners.length,
        'points': 20,
      });
    }
    if (hold != null) await hold!.future;
    return _checkIn(f);
  }

  http.Response _checkIn(Map<String, String> f) {
    if (rateLimited) return _fail('rate_limited', 429);
    final id = int.parse(f['landmark_id']!);
    for (final p in partners) {
      if (p['id'] == id) return _partnerCheckIn(p, f);
    }
    final already = stamps.containsKey(id);
    var bonus = 0;
    if (!already) {
      if (f['is_mock'] == '1') return _fail('mock');
      if (double.parse(f['accuracy_m']!) > 100) return _fail('inaccurate');
      final place = places.firstWhere((p) => p.id == id);
      final distance =
          _at(double.parse(f['lat']!)).distanceTo(place.lat, 101.7115).round();
      if (distance > 200) {
        return _fail(
            'too_far', 422, {'distance_m': distance, 'radius_m': 200});
      }
      stamps[id] = now;
      if (stamps.length == 3) {
        bonus = 100;
        bonusAwarded = true;
      }
      balance += 20 + bonus;
    }
    final base = already ? 0 : 20;
    return _json({
      'ok': true,
      'already_stamped': already,
      'stamp': {'landmark_id': id, 'stamped_at': stamps[id]},
      'points': {'base': base, 'bonus': bonus, 'total': base + bonus},
      'balance': balance,
      'collected': stamps.length,
      'total': 3,
      'all_bonus': {'points': 100, 'awarded': bonusAwarded},
    });
  }

  http.Response _partnerCheckIn(
      Map<String, Object?> p, Map<String, String> f) {
    final id = p['id'] as int;
    final already = badges.containsKey(id);
    if (!already) {
      if (p['checkin_method'] == 'qr') return _fail('qr_only');
      if (f['is_mock'] == '1') return _fail('mock');
      if (double.parse(f['accuracy_m']!) > 150) return _fail('inaccurate');
      final distance = _at(double.parse(f['lat']!))
          .distanceTo(p['lat']! as double, 101.7115)
          .round();
      if (distance > 100) {
        return _fail('too_far', 422, {'distance_m': distance, 'radius_m': 100});
      }
      badges[id] = now;
      balance += 20;
    }
    final base = already ? 0 : 20;
    return _json({
      'ok': true,
      'already_stamped': already,
      'stamp': {'landmark_id': id, 'type': 'partner', 'stamped_at': badges[id]},
      'points': {'base': base, 'bonus': 0, 'total': base},
      'balance': balance,
      'collected': badges.length,
      'total': partners.length,
      'all_bonus': {'points': 100, 'awarded': bonusAwarded},
    });
  }

  static http.Response _fail(String reason,
          [int status = 422, Map<String, Object> extra = const {}]) =>
      _json({'ok': false, 'reason': reason, 'error': 'Server text', ...extra},
          status);

  static http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body), status,
      headers: {'content-type': 'application/json; charset=utf-8'});
}

Map<String, Object?> _partner(
  int id,
  String name, {
  String? category = 'Cafe',
  double lat = 3.1576,
  String? review,
  String? color,
  String method = 'gps',
}) =>
    {
      'id': id,
      'name': name,
      'short_description': 'About $name.',
      'category': category,
      'address': '$id Jalan Test',
      'review_url': review,
      'image': null,
      'badge_image': null,
      'stamp_color': color,
      'lat': lat,
      'lng': 101.7115,
      'radius_m': 100,
      'checkin_method': method,
    };

void main() {
  late AuthViewModel auth;
  late _FakeAuthRepository authRepository;
  late _FakeAnalytics analytics;
  late _FakeLocation location;
  late ShellViewModel shell;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    authRepository = _FakeAuthRepository();
    auth = AuthViewModel(authRepository)..continueAsGuest();
    analytics = _FakeAnalytics();
    location = _FakeLocation();
    shell = ShellViewModel()..switchTo(ShellTab.passport);
  });

  Future<void> pump(
    WidgetTester tester,
    _Server server, {
    bool member = true,
    String token = 't',
    Size size = const Size(360, 1000),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (member) await auth.loginWithGoogle();
    final api = ApiClient(httpClient: MockClient(server.handle))
      ..authToken = member ? token : null;
    await tester.pumpWidget(MultiProvider(
      key: UniqueKey(), // A new app each time, as after closing it.
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: shell),
        Provider<AnalyticsService>.value(value: analytics),
        Provider<DeviceLocationService>.value(value: location),
        Provider(
            create: (_) =>
                StampRepository(apiClient: api, cache: ResponseCache())),
        ChangeNotifierProvider(
            create: (_) => PointsViewModel(
                repository: PointsRepository(apiClient: api), auth: auth)
              ..init()),
        ChangeNotifierProvider(
            create: (c) =>
                StampCountViewModel(repository: c.read(), auth: auth)..init()),
      ],
      child: MaterialApp(
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!),
        home: Scaffold(
          body: Column(children: [
            // Home and Profile read the same count.
            Consumer<StampCountViewModel>(
                builder: (_, count, __) => Text('count ${count.collected}')),
            const Expanded(child: PassportPage()),
          ]),
          // As in ShellPage.
          floatingActionButton: TravelBuddyFab(onPressed: () {}),
          bottomNavigationBar: ShellBottomBar(
              currentTab: ShellTab.passport, onSelected: (_) {}),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).first);
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  PassportViewModel viewModel(WidgetTester tester) => tester
      .element(find.byType(PassportHeader))
      .read<PassportViewModel>();

  testWidgets('guest: all locked, sign-in banner, no location or points',
      (tester) async {
    final server = _Server({1: _Server.now});
    await pump(tester, server, member: false);
    expect(find.text('KL Passport'), findsOneWidget);
    expect(find.text('Sign in free to collect stamps and earn points'),
        findsOneWidget);
    expect(find.text('Locked'), findsNWidgets(3));
    expect(find.textContaining('pts'), findsNothing);
    expect(find.textContaining('collected'), findsNothing);
    expect(server.requests.map((r) => r.keys.first),
        unorderedEquals(['appStampPlacesPublic', 'appPartnerBadgesPublic']));
    expect(server.requests.any((r) => r.containsKey('token')), isFalse);
    expect(find.text('count null'), findsOneWidget);

    await tap(tester, 'KL Tower');
    expect(find.text('About KL Tower.'), findsOneWidget);
    expect(find.text('Open in Google Maps'), findsOneWidget);
    expect(find.text('Check in'), findsNothing);
    expect(location.reads + location.prompts, 0);
    expect(analytics.events, ['open guest', 'detail 2 false']);
  });

  testWidgets('member: header, dates on the city clock, sections',
      (tester) async {
    // 23:50 UTC on the 11th is the 12th in KL.
    await pump(tester, _Server({1: '2026-11-11T23:50:00Z'}));
    expect(find.text('KL PASSPORT'), findsOneWidget);
    expect(find.text("Aisyah's Passport"), findsOneWidget);
    expect(find.text('Stamps'), findsOneWidget);
    expect(
        tester.getCenter(find.text('100 pts')).dy,
        lessThan(tester.getTopLeft(find.text("Aisyah's Passport")).dy));
    expect(find.text('100 pts'), findsOneWidget);
    expect(find.text('1 of 3 KL Stamps collected'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('12 NOV'), findsOneWidget);
    expect(find.text('Locked'), findsNWidgets(2));
    expect(find.text('Badges'), findsOneWidget);
    expect(find.text('Rewards'), findsOneWidget);

    await tap(tester, 'Petronas Twin Towers');
    expect(find.text('Collected on 12 November 2026'), findsOneWidget);
    expect(find.text('Check in'), findsNothing);
  });

  testWidgets('near: check in, stamp animation, points, refresh',
      (tester) async {
    final server = _Server();
    await pump(tester, server);
    expect(find.text('GPS Nearby · 0 m'), findsOneWidget);
    expect(find.text("You're near Petronas Twin Towers"), findsOneWidget);

    await tester.tap(find.text('Check in'));
    await tester.pump(); // Sent and answered.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320)); // Scrolled.
    await tester.pump(const Duration(milliseconds: 100)); // Dropping.
    expect(find.text('24 DEC'), findsOneWidget);
    expect(find.text('Petronas Twin Towers Inked!'), findsNothing);

    // A tap skips the rest.
    await tester.tapAt(const Offset(180, 900));
    await tester.pumpAndSettle();
    expect(find.text('Petronas Twin Towers Inked!'), findsOneWidget);
    expect(
        find.text(
            'You earned +20 Passport points. 1 of 3 stamps collected!',
            findRichText: true),
        findsOneWidget);
    expect(find.text('New balance: 120 pts'), findsOneWidget);
    expect(find.text('count 1'), findsOneWidget);
    expect(find.byType(QuizCelebration), findsNothing);

    await tap(tester, 'Keep exploring');
    expect(find.text('24 DEC'), findsOneWidget);
    expect(find.text('1 of 3 KL Stamps collected'), findsOneWidget);
    expect(find.text('120 pts'), findsOneWidget);
    // The next one is about 520 m away: no button.
    expect(find.textContaining('Nearest · 52'), findsOneWidget);
    expect(find.text('Check in'), findsNothing);

    final sent =
        server.requests.firstWhere((r) => r.containsKey('appCheckIn'));
    expect(sent['landmark_id'], '1');
    expect(sent['lat'], '3.1576');
    expect(sent['accuracy_m'], '8.0');
    expect(sent['is_mock'], '0');
    expect(analytics.events, [
      'open member',
      'attempt 1 true ok',
      'stamp 1 20',
    ]);
  });

  testWidgets('double tap sends one check-in', (tester) async {
    final server = _Server()..hold = Completer();
    await pump(tester, server);
    await tester.tap(find.text('Check in'));
    await tester.tap(find.text('Check in'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Check in'), findsNothing); // A spinner instead.
    server.hold!.complete();
    await tester.pumpAndSettle();
    expect(server.count('appCheckIn'), 1);
  });

  testWidgets('last stamp: bonus celebration, then the complete card',
      (tester) async {
    await pump(tester, _Server({2: _Server.now, 3: _Server.now}));
    await tap(tester, 'Check in');
    expect(find.byType(QuizCelebration), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Passport Complete — All 3 KL Stamps Inked!')),
        findsOneWidget);
    expect(find.textContaining('+20 Passport points', findRichText: true),
        findsOneWidget);
    expect(find.text('All-stamps bonus: +100 pts'), findsNWidgets(2));
    expect(find.text('New balance: 220 pts'), findsOneWidget);
    await tap(tester, 'Keep exploring');
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Passport Complete — All 3 KL Stamps Inked!'),
        findsOneWidget);
    expect(find.textContaining('Nearest'), findsNothing);
    expect(analytics.events.last, 'complete 100');
  });

  testWidgets('too far from the detail sheet: the server\'s distance',
      (tester) async {
    await pump(tester, _Server());
    await tap(tester, 'KL Tower');
    // The near card's own button is behind the sheet.
    await tester.tap(find.text('Check in').last);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r"You're 52\d m away — get within 200 m")),
        findsWidgets);
    expect(find.text('Locked'), findsWidgets);
    expect(analytics.events.last, 'attempt 2 false too_far');
  });

  testWidgets('check in from the sheet closes it and shows the stamp',
      (tester) async {
    await pump(tester, _Server());
    await tap(tester, 'Petronas Twin Towers');
    await tester.tap(find.text('Check in').last);
    await tester.pumpAndSettle();
    expect(find.text('Open in Google Maps'), findsNothing);
    expect(find.text('Petronas Twin Towers Inked!'), findsOneWidget);
  });

  testWidgets('server refusals and a mock location', (tester) async {
    final server = _Server();
    await pump(tester, server);

    location.fix = _at(3.1576, mock: true);
    await tap(tester, 'Check in');
    expect(find.textContaining("doesn't work with a mock location"),
        findsOneWidget);
    expect(find.text('1 of 3 KL Stamps collected'), findsNothing);

    location.fix = _at(3.1576, accuracy: 150);
    await tap(tester, 'Check in');
    expect(find.textContaining("isn't accurate enough"), findsOneWidget);

    location.approximate = true;
    await tap(tester, 'Check in');
    expect(find.textContaining('approximate location'), findsOneWidget);
    await tap(tester, 'Open settings');
    expect(location.appSettings, 1);

    server.rateLimited = true;
    await tap(tester, 'Check in');
    expect(find.textContaining('Too many check-in attempts'), findsOneWidget);
    server.rateLimited = false;

    // Debug builds can pass a mock position off as real.
    location.fix = _at(3.1576, mock: true);
    viewModel(tester).setDebugBypassMock(true);
    await tester.pump();
    await tap(tester, 'Check in');
    expect(find.text('Petronas Twin Towers Inked!'), findsOneWidget);
  });

  testWidgets('already stamped on another phone: date shown, no points',
      (tester) async {
    final server = _Server();
    await pump(tester, server);
    server.stamps[1] = '2026-12-20T10:00:00+08:00';
    await tap(tester, 'Check in');
    expect(find.text('You already have this stamp.'), findsOneWidget);
    expect(find.text('20 DEC'), findsOneWidget);
    expect(find.textContaining('Inked!'), findsNothing);
    expect(analytics.events.last, 'attempt 1 false already_stamped');
  });

  testWidgets('offline check-in: message, then Try again works',
      (tester) async {
    final server = _Server();
    await pump(tester, server);
    server.offline = true;
    await tap(tester, 'Check in');
    expect(find.text('No internet connection. Please try again.'),
        findsOneWidget);
    expect(find.text('0 of 3 KL Stamps collected'), findsOneWidget);
    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text('Petronas Twin Towers Inked!'), findsOneWidget);
  });

  testWidgets('permission: explained first, refused, blocked, allowed',
      (tester) async {
    location
      ..state = LocationAccess.denied
      ..afterPrompt = LocationAccess.denied;
    await pump(tester, _Server());
    expect(location.prompts, 0);
    expect(
        find.text('We use your location only while the Passport is open, to '
            'find stamps and partners near you and confirm check-ins.'),
        findsOneWidget);

    await tap(tester, 'Use my location');
    expect(location.prompts, 1);
    expect(location.reads, 0);
    location.afterPrompt = LocationAccess.deniedForever;
    await tap(tester, 'Try again');
    expect(find.textContaining('Location is blocked'), findsOneWidget);
    await tap(tester, 'Open settings');
    expect(location.appSettings, 1);

    // Allowed in Settings, then back in the app.
    location.state = LocationAccess.granted;
    viewModel(tester).onAppShown();
    await tester.pumpAndSettle();
    expect(find.text("You're near Petronas Twin Towers"), findsOneWidget);
  });

  testWidgets('location off, and no position found', (tester) async {
    location.state = LocationAccess.serviceOff;
    await pump(tester, _Server());
    await tap(tester, 'Turn on location');
    expect(location.locationSettings, 1);
    location
      ..state = LocationAccess.granted
      ..fix = null;
    viewModel(tester).onAppShown();
    await tester.pumpAndSettle();
    expect(find.textContaining("couldn't find your location"), findsOneWidget);
    location.fix = _at(3.1576);
    await tap(tester, 'Try again');
    expect(find.text('Check in'), findsOneWidget);
  });

  testWidgets('no location while another tab is showing', (tester) async {
    await pump(tester, _Server());
    expect(location.reads, 1);
    shell.switchTo(ShellTab.home);
    await tester.pumpAndSettle();
    viewModel(tester)
      ..onAppShown()
      ..locate();
    await tester.pumpAndSettle();
    expect(location.reads, 1);
    shell.switchTo(ShellTab.passport);
    await tester.pumpAndSettle();
    expect(location.reads, 2);
  });

  for (final leave in ['tab', 'app']) {
    testWidgets('leaving the $leave stops a reading, also during a check-in',
        (tester) async {
      final server = _Server();
      await pump(tester, server);
      void go() => leave == 'tab'
          ? shell.switchTo(ShellTab.home)
          : viewModel(tester).onAppHidden();
      void back() => leave == 'tab'
          ? shell.switchTo(ShellTab.passport)
          : viewModel(tester).onAppShown();

      location.waiting = Completer();
      viewModel(tester).locate();
      await tester.pump();
      expect(location.reads, 2);
      go();
      await tester.pumpAndSettle();
      expect(location.stopped, 1);

      location.waiting = null;
      back();
      await tester.pumpAndSettle();
      expect(location.reads, 3);
      location.waiting = Completer();
      await tester.tap(find.text('Check in'));
      await tester.pump();
      expect(location.reads, 4);
      go();
      await tester.pumpAndSettle();
      expect(location.stopped, 2);
      expect(server.count('appCheckIn'), 0);
      expect(viewModel(tester).isCheckingIn, isFalse);
      expect(viewModel(tester).failure, isNull);
      expect(analytics.events.last, 'attempt 1 false left');

      location.waiting = null;
      back();
      await tester.pumpAndSettle();
      await tap(tester, 'Check in');
      expect(find.text('Petronas Twin Towers Inked!'), findsOneWidget);
    });
  }

  for (final size in const [Size(320, 568), Size(360, 640), Size(412, 915)]) {
    testWidgets('scrolls clear of the Travel Buddy button (${size.width})',
        (tester) async {
      await pump(tester, _Server(), size: size);
      tester.view.padding = const FakeViewPadding(top: 30, bottom: 48);
      await tester.pumpAndSettle();
      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      final button = tester.getRect(find.byType(TravelBuddyFab)).top;
      final toggle = find.byType(SwitchListTile); // Debug builds only; last.
      expect(tester.getRect(toggle).bottom, lessThanOrEqualTo(button));
      expect(tester.getRect(find.text('Dataran Merdeka')).bottom,
          lessThan(tester.getRect(toggle).top));
    });
  }

  testWidgets('offline: saved stamps, but never another session\'s',
      (tester) async {
    final server = _Server({1: _Server.now});
    await pump(tester, server);
    server.offline = true;
    await pump(tester, server);
    expect(find.text("You're offline. Showing your last saved stamps."),
        findsOneWidget);
    expect(find.text('24 DEC'), findsOneWidget);
    expect(find.textContaining('pts'), findsNothing);

    await pump(tester, server, token: 'other');
    expect(find.textContaining("Couldn't load the Passport"), findsOneWidget);
    expect(find.text('24 DEC'), findsNothing);
    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text('1 of 3 KL Stamps collected'), findsOneWidget);
  });

  testWidgets('saved passport complete, then a new place: located again',
      (tester) async {
    final server =
        _Server({1: _Server.now, 2: _Server.now, 3: _Server.now});
    await pump(tester, server);
    expect(location.reads, 0);
    server.stamps.remove(1); // As if place 1 was just added.
    await pump(tester, server);
    expect(find.text("You're near Petronas Twin Towers"), findsOneWidget);
  });

  testWidgets('session expired: back to the guest passport', (tester) async {
    await pump(tester, _Server({1: _Server.now}));
    // The listener was added in setUp, outside the test's fake clock.
    await tester.runAsync(() async {
      authRepository.expired.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('Locked'), findsNWidgets(3));
    expect(find.text('24 DEC'), findsNothing);
    expect(find.textContaining('Aisyah'), findsNothing);
  });

  testWidgets('no artwork or colour: initials in a readable ink',
      (tester) async {
    await pump(tester, _Server({3: _Server.now}), brightness: Brightness.dark);
    final initials = tester.widget<Text>(find.text('DM'));
    expect(initials.style?.color, AppColors.light.primary);
    expect(stampInitials('Petronas Twin Towers (KLCC)'), 'PTT');
    expect(stampInitials('KL Tower'), 'KT');
  });

  group('partner badges', () {
    _Server server() => _Server()
      ..partners = [
        _partner(11, 'Kopi House', lat: 3.1590), // 156 m from the towers
        _partner(12, 'Batik Shop',
            category: 'Shopping',
            lat: 3.1700,
            review: 'https://example.com/batik'),
        _partner(13, 'Quiet Place', category: null, lat: 3.2),
      ];

    testWidgets('guest: all locked, own banner, chips from the data',
        (tester) async {
      await pump(tester, server(), member: false);
      await tap(tester, 'Badges');
      expect(find.text('Sign in free to earn partner badges'), findsOneWidget);
      expect(find.text('Sign in free to collect stamps and earn points'),
          findsNothing);
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(3));
      expect(find.textContaining('partner badges'), findsOneWidget); // Banner.
      expect(find.text('All'), findsOneWidget);
      await tap(tester, 'Batik Shop');
      expect(find.text('About Batik Shop.'), findsOneWidget);
      expect(find.text('12 Jalan Test'), findsOneWidget);
      expect(find.text('Read our review'), findsOneWidget);
      expect(find.text('Check in'), findsNothing);
      expect(find.text('Sign in'), findsWidgets);
      expect(location.reads + location.prompts, 0);
      expect(analytics.events, ['open guest', 'badges', 'partner 12']);
      await tap(tester, 'Read our review');
      expect(analytics.events.last, 'review 12');
    });

    testWidgets('category filter', (tester) async {
      final s = server()..badges[11] = '2026-11-11T23:50:00Z';
      await pump(tester, s);
      await tap(tester, 'Badges');
      expect(find.text('1 of 3 partner badges'), findsOneWidget);
      expect(find.text('12 NOV'), findsOneWidget); // The city's clock.
      expect(find.text('Shopping'), findsNWidgets(2)); // Chip and card.
      await tap(tester, 'Shopping');
      expect(find.byType(PartnerCard), findsOneWidget);
      expect(find.text('Batik Shop'), findsOneWidget);
      expect(find.text('1 of 3 partner badges'), findsOneWidget);
      await tap(tester, 'All');
      expect(find.byType(PartnerCard), findsNWidgets(3));

      await tap(tester, 'Kopi House');
      expect(find.text('Collected on 12 November 2026'), findsOneWidget);
      expect(find.text('Read our review'), findsNothing);
      expect(
          find.descendant(
              of: find.byType(BottomSheet), matching: find.text('Check in')),
          findsNothing);
    });

    testWidgets('near card: the closest within reach, stamp or partner',
        (tester) async {
      final s = server();
      await pump(tester, s);
      // In reach of the stamp only (the partner's radius is 100 m).
      expect(find.text("You're near Petronas Twin Towers"), findsOneWidget);
      expect(find.text('Stamp'), findsOneWidget);

      // In reach of both: the partner is closer.
      location.fix = _at(3.1588);
      viewModel(tester).locate();
      await tester.pumpAndSettle();
      expect(find.text("You're near Kopi House"), findsOneWidget);
      expect(find.text('Partner'), findsOneWidget);

      // In reach of none: the nearest and its distance.
      location.fix = _at(3.1800);
      viewModel(tester).locate();
      await tester.pumpAndSettle();
      expect(find.text('Batik Shop'), findsOneWidget);
      expect(find.text('Nearest · 1.1 km'), findsOneWidget);
      expect(find.text('Check in'), findsNothing);
    });

    testWidgets('check in from the Stamps tab: the badge pops on its own tab',
        (tester) async {
      final s = server();
      location.fix = _at(3.1590, accuracy: 140); // Indoors.
      await pump(tester, s);
      viewModel(tester).selectCategory('Shopping'); // Hides Kopi House.
      await tester.pump();
      await tester.tap(find.text('Check in'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(BadgePop), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Badge earned · +20 pts'), findsOneWidget);
      expect(find.text('New balance: 120 pts'), findsOneWidget);
      expect(find.textContaining('Inked!'), findsNothing);

      await tap(tester, 'Keep exploring');
      expect(find.text('1 of 3 partner badges'), findsOneWidget);
      expect(find.text('24 DEC'), findsOneWidget);
      expect(find.text('120 pts'), findsOneWidget);
      // The stamps are untouched.
      expect(find.text('0 of 3 KL Stamps collected'), findsOneWidget);
      expect(find.text('count 0'), findsOneWidget);
      expect(s.count('appPartnerBadges'), 2);
      expect(s.count('appCheckIn'), 1);
      expect(analytics.events,
          ['open member', 'attempt 11 true ok', 'badge 11 20']);
    });

    testWidgets('a stamp checked in from the Badges tab opens Stamps',
        (tester) async {
      await pump(tester, server());
      await tap(tester, 'Badges');
      await tap(tester, 'Check in');
      expect(find.text('Petronas Twin Towers Inked!'), findsOneWidget);
      await tap(tester, 'Keep exploring');
      expect(find.byType(StampCard), findsNWidgets(3));
    });

    testWidgets('the last badge is not a complete passport', (tester) async {
      final s = _Server()..partners = [_partner(11, 'Kopi House')];
      await pump(tester, s);
      await tap(tester, 'Badges');
      await tap(tester, 'Kopi House');
      await tester.tap(find.text('Check in').last);
      await tester.pumpAndSettle();
      expect(find.text('1 of 1 partner badges'), findsNWidgets(2));
      expect(find.byType(QuizCelebration), findsNothing);
      expect(analytics.events.last, 'badge 11 20');
    });

    testWidgets('sheet: check in only when nearby', (tester) async {
      final s = server();
      await pump(tester, s);
      await tap(tester, 'Badges');
      await tap(tester, 'Kopi House');
      expect(find.text("You're 156 m away — get within 100 m"), findsOneWidget);
      location.fix = _at(3.1590);
      await tap(tester, 'Update my location');
      await tester.tap(find.text('Check in').last);
      await tester.pumpAndSettle();
      expect(find.text('Badge earned · +20 pts'), findsOneWidget);
    });

    testWidgets('inaccurate, and already earned on another phone',
        (tester) async {
      final s = server();
      location.fix = _at(3.1590, accuracy: 200);
      await pump(tester, s);
      await tap(tester, 'Check in');
      expect(find.textContaining("isn't accurate enough"), findsOneWidget);
      location.fix = _at(3.1590);
      s.badges[11] = '2026-12-20T10:00:00+08:00';
      await tap(tester, 'Check in');
      expect(find.text('You already have this badge.'), findsOneWidget);
      expect(find.textContaining('Badge earned'), findsNothing);
      expect(analytics.events.last, 'attempt 11 false already_stamped');
    });

    testWidgets('QR-only partners are never offered', (tester) async {
      await pump(
          tester,
          _Server({1: _Server.now, 2: _Server.now, 3: _Server.now})
            ..partners = [_partner(11, 'Kopi House', method: 'qr')]);
      expect(find.text('Check in'), findsNothing);
      expect(location.reads, 0);
      await tap(tester, 'Badges');
      await tap(tester, 'Kopi House');
      expect(find.textContaining('needs a QR code'), findsOneWidget);
      expect(find.text('Check in'), findsNothing);
    });

    testWidgets('all stamps collected: partners are still found',
        (tester) async {
      location.fix = _at(3.1590);
      await pump(
          tester,
          _Server({1: _Server.now, 2: _Server.now, 3: _Server.now})
            ..partners = [_partner(11, 'Kopi House', lat: 3.1590)]);
      expect(find.text("You're near Kopi House"), findsOneWidget);
      expect(find.text('Passport Complete — All 3 KL Stamps Inked!'),
          findsOneWidget);
    });

    testWidgets('empty, failed and offline', (tester) async {
      final s = _Server();
      await pump(tester, s);
      await tap(tester, 'Badges');
      expect(find.text('No partners yet'), findsOneWidget);

      s.partners = server().partners;
      s.badges[11] = _Server.now;
      s.partnersFail = true;
      await pump(tester, s, token: 'other');
      expect(find.text('0 of 3 KL Stamps collected'), findsOneWidget);
      await tap(tester, 'Badges');
      expect(find.textContaining("Couldn't load the partners"), findsOneWidget);
      s.partnersFail = false;
      await tap(tester, 'Try again');
      expect(find.text('1 of 3 partner badges'), findsOneWidget);

      s.offline = true;
      await pump(tester, s, token: 'other');
      await tap(tester, 'Badges');
      expect(find.text("You're offline. Showing your last saved badges."),
          findsOneWidget);
      expect(find.text('24 DEC'), findsOneWidget);
    });

    test('colours, icons and links', () {
      final colored =
          PartnerPlace.fromJson(_partner(1, 'A', color: '#0F766E'));
      expect(partnerColor(colored, ['Cafe']), const Color(0xFF0F766E));
      final cafe = PartnerPlace.fromJson(_partner(1, 'A'));
      final shop = PartnerPlace.fromJson(_partner(2, 'B', category: 'Shop'));
      const both = ['Cafe', 'Shop'];
      expect(partnerColor(cafe, both), isNot(partnerColor(shop, both)));
      expect(partnerCategoryIcon('Food & Beverage'), Icons.restaurant);
      expect(partnerCategoryIcon('Barber'), Icons.storefront);
      expect(partnerCategoryIcon(null), Icons.storefront);
      expect(
          PartnerPlace.fromJson(_partner(1, 'A', review: 'javascript:x'))
              .reviewUrl,
          isNull);
    });

    for (final brightness in Brightness.values) {
      testWidgets('fits 320 wide with 1.5x text (${brightness.name})',
          (tester) async {
        await pump(tester, server()..badges[13] = _Server.now,
            size: const Size(320, 640), textScale: 1.5, brightness: brightness);
        location.fix = _at(3.1590);
        await tap(tester, 'Badges');
        await tap(tester, 'Kopi House');
        await tap(tester, 'Update my location');
        await tester.ensureVisible(find.text('Check in').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Check in').last);
        await tester.pumpAndSettle();
        await tap(tester, 'Keep exploring');
        expect(find.text('2 of 3 partner badges'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('fits 320 wide with 1.5x text (${brightness.name})',
        (tester) async {
      await pump(tester, _Server({2: _Server.now, 3: _Server.now}),
          size: const Size(320, 640), textScale: 1.5, brightness: brightness);
      await tap(tester, 'Petronas Twin Towers');
      await tester.ensureVisible(find.text('Check in').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check in').last);
      await tester.pumpAndSettle();
      await tap(tester, 'Keep exploring');
      expect(find.text('100%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
