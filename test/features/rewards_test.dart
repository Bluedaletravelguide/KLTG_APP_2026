import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/uuid.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/repositories/points_repository.dart';
import 'package:kltheguide/data/repositories/reward_repository.dart';
import 'package:kltheguide/data/repositories/stamp_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/device_location_service.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/auth/sign_in_page.dart';
import 'package:kltheguide/features/passport/passport_page.dart';
import 'package:kltheguide/features/passport/points_view_model.dart';
import 'package:kltheguide/features/passport/stamp_count_view_model.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_celebration.dart';
import 'package:kltheguide/features/rewards/widgets/gift_box.dart';
import 'package:kltheguide/features/rewards/widgets/reward_button.dart';
import 'package:kltheguide/features/shell/shell_tab.dart';
import 'package:kltheguide/features/shell/shell_view_model.dart';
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
  Future<void> logPassportOpen({required bool isMember}) async {}
  @override
  Future<void> logBadgesTabOpen() async {}
  @override
  Future<void> logRewardsOpen({required bool isMember}) async =>
      events.add('open $isMember');
  @override
  Future<void> logRewardTierOpen({required int rewardId}) async =>
      events.add('tier $rewardId');
  @override
  Future<void> logRewardItemView(
          {required int rewardId, required int itemId}) async =>
      events.add('item $rewardId $itemId');
  @override
  Future<void> logPointsHistoryOpen() async => events.add('history');
  @override
  Future<void> logRewardRedeemStart(
          {required int rewardId,
          required int itemId,
          required int points}) async =>
      events.add('start $rewardId $itemId $points');
  @override
  Future<void> logRewardRedeemed(
          {required int rewardId,
          required int itemId,
          required int points}) async =>
      events.add('redeemed $rewardId $itemId $points');
  @override
  Future<void> logRewardRedeemFailed(
          {required int rewardId,
          required int itemId,
          required String reason}) async =>
      events.add('failed $rewardId $itemId $reason');
  @override
  Future<void> logMyVouchersOpen() async => events.add('vouchers');
  @override
  Future<void> logOfficeMapsOpen() async => events.add('maps');
  @override
  Future<void> logOfficeCall() async => events.add('call');
}

class _NoLocation extends Fake implements DeviceLocationService {
  @override
  Future<LocationAccess> access({bool request = false}) async =>
      LocationAccess.denied;
  @override
  void stop() {}
}

/// Answers like the live `appRewards...` actions.
class _Server {
  int balance = 520;
  bool soldOut = false;
  bool hasItems = true;
  bool teaser = false;
  bool live = true;

  /// A second, smaller tier.
  bool second = false;

  /// What is left of vouchers 71, 72, ... of tier 7.
  List<int> left = [3, 6];

  /// The server's words when it has no vouchers to show.
  String? itemsMessage;
  bool offline = false;
  bool allStamps = false;

  /// Redeems, but the answer gets lost on the way.
  bool loseAnswer = false;
  String? refuse;
  Completer<void>? hold;
  List<Map<String, Object?>> claims = [];
  final Map<String, Map<String, Object?>> _byRequest = {};
  final List<Map<String, String>> requests = [];

  List<String?> get requestIds => [
        for (final r in requests)
          if (r.containsKey('appRedeemReward')) r['request_id'],
      ];
  int count(String action) =>
      requests.where((r) => r.containsKey(action)).length;

  static const office = {
    'name': 'Test Office',
    'address': '1 Jalan Test',
    'phone': '+603 1234',
    'whatsapp': null,
    'maps_url': 'https://maps.example.com/x',
    'hours': {'weekday': '9.00am - 6.00pm', 'saturday': null, 'sunday': null},
  };

  static Map<String, Object?> claim(int id, String status,
          {String title = 'Dining Voucher'}) =>
      {
        'id': id,
        'claim_code': 'KLTG-AAAA-000$id',
        'status': status,
        'reward': {'id': 7, 'title': 'x', 'value_label': 'RM100'},
        'voucher': {
          'partner_name': 'Test Bistro',
          'partner_logo': null,
          'category': 'Dining',
          'title': title,
          'value': 'RM100',
          'how_to_use': 'Show it to the staff.',
          'partner_valid_until': '2027-06-30',
        },
        'points_spent': 500,
        'redeemed_at': '2026-12-23T10:00:00+08:00',
        'collect_by': '2027-01-22',
        'days_left': 30,
        // Still the 13th in UTC.
        'collected_at':
            status == 'collected' ? '2026-11-14T00:30:00+08:00' : null,
      };

  Future<http.Response> handle(http.Request request) async {
    final f = request.bodyFields;
    requests.add(f);
    if (offline) throw http.ClientException('offline');
    if (f.containsKey('appPointsBalance')) {
      return _json({'ok': true, 'balance': balance});
    }
    if (f.containsKey('appPointsHistory')) {
      final first = (f['offset'] ?? '0') == '0';
      return _json({
        'ok': true,
        'balance': balance,
        'items': [
          first
              ? {
                  'source': 'reward_redeem',
                  'amount': -500,
                  'created_at': '2026-12-23T10:00:00+08:00'
                }
              : {
                  'source': 'something_new',
                  'amount': 20,
                  'created_at': '2026-12-01T10:00:00+08:00'
                },
        ],
        'has_more': first,
      });
    }
    final guest = f.containsKey('appRewardsPublic');
    if (guest || f.containsKey('appRewards')) {
      return _json({
        'ok': true,
        if (!guest) 'balance': balance,
        'rewards': [
          if (live)
            _tier(7, 500, 'RM100', guest,
                available: !soldOut, hasItems: hasItems),
          if (second)
            _tier(9, 200, 'RM50', guest, available: true, hasItems: true),
          if (teaser) {'id': 8, 'status': 'teaser', 'title': 'Mystery reward'},
        ],
        'office': office,
        'terms': 'General terms.',
        'collect_days': 30,
      });
    }
    if (f.containsKey('appRewardItems')) {
      return _json({
        'ok': true,
        'items': [
          for (final (i, n) in left.indexed)
            {
              'id': 71 + i,
              'partner_name': i == 0 ? 'Test Cafe' : 'Test Spa',
              'partner_logo': null,
              'category': i == 0 ? 'Cafe' : 'Wellness',
              'voucher_title': i == 0 ? 'Coffee for two' : 'Foot massage',
              'voucher_value': 'RM100',
              'how_to_use': 'Show it at the counter.',
              'partner_valid_until': '2027-05-31',
              'quantity_left': n,
            },
        ],
        if (itemsMessage != null) 'message': itemsMessage,
      });
    }
    if (f.containsKey('appRedeemReward')) return _redeem(f);
    if (f.containsKey('appMyVouchers')) {
      return _json({'ok': true, 'vouchers': claims, 'office': office});
    }
    if (f.keys.any((k) => k.startsWith('appStampPlaces'))) {
      return _json({
        'ok': true,
        'places': [
          {
            'id': 1,
            'name': 'KL Tower',
            'short_description': '',
            'lat': 3.1,
            'lng': 101.7,
            'radius_m': 200,
            'stamped': allStamps,
            'stamped_at': allStamps ? '2026-12-01T10:00:00+08:00' : null,
          }
        ],
        'collected': allStamps ? 1 : 0,
        'total': 1,
        'all_bonus': {'points': 100, 'awarded': allStamps},
      });
    }
    return _json({
      'ok': true,
      'partners': [],
      'categories': [],
      'collected': 0,
      'total': 0
    });
  }

  Map<String, Object?> _tier(int id, int cost, String value, bool guest,
          {required bool available, required bool hasItems}) =>
      {
        'id': id,
        'status': 'live',
        'title': 'Tier $id',
        'value_label': value,
        'description': null,
        'points_cost': cost,
        'terms': 'Reward terms.',
        'image': null,
        'available': available,
        'has_items': hasItems,
        'points_needed': guest ? null : (balance >= cost ? 0 : cost - balance),
      };

  Future<http.Response> _redeem(Map<String, String> f) async {
    await hold?.future;
    final again = _byRequest[f['request_id']];
    if (again != null) return _claimed(again, repeated: true);
    if (refuse case final reason?) {
      return _json({
        'ok': false,
        'reason': reason,
        'error': 'Server text',
        if (reason == 'not_enough_points') ...{
          'points_needed': 500 - balance,
          'balance': balance,
        },
      }, 422);
    }
    final cost = f['reward_id'] == '9' ? 200 : 500;
    balance -= cost;
    final made = {...claim(1, 'reserved'), 'points_spent': cost};
    claims = [made, ...claims];
    _byRequest[f['request_id']!] = made;
    if (loseAnswer) throw http.ClientException('reset');
    return _claimed(made);
  }

  http.Response _claimed(Map<String, Object?> made, {bool repeated = false}) =>
      _json({
        'ok': true,
        'repeated': repeated,
        'claim': made,
        'points_spent': made['points_spent'],
        'balance': balance,
      });

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status,
          headers: {'content-type': 'application/json; charset=utf-8'});
}

void main() {
  late AuthViewModel auth;
  late _FakeAnalytics analytics;
  late _Server server;
  late _FakeAuthRepository authRepository;
  String? clipboard;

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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    authRepository = _FakeAuthRepository();
    auth = AuthViewModel(authRepository)..continueAsGuest();
    analytics = _FakeAnalytics();
    server = _Server();
    clipboard = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
  });

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester tester, {
    bool member = true,
    bool openRewards = true,
    double textScale = 1,
    Size size = const Size(360, 1400),
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    if (member) await auth.loginWithGoogle();
    final api = ApiClient(httpClient: MockClient(server.handle))
      ..authToken = member ? 't' : null;
    await tester.pumpWidget(MultiProvider(
      key: UniqueKey(), // A new app each time, as after closing it.
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
            create: (_) => ShellViewModel()..switchTo(ShellTab.passport)),
        Provider<AnalyticsService>.value(value: analytics),
        Provider<DeviceLocationService>(create: (_) => _NoLocation()),
        Provider(create: (_) => PointsRepository(apiClient: api)),
        Provider(
            create: (_) =>
                StampRepository(apiClient: api, cache: ResponseCache())),
        Provider(
            create: (_) =>
                RewardRepository(apiClient: api, cache: ResponseCache())),
        ChangeNotifierProvider(
            create: (c) =>
                PointsViewModel(repository: c.read(), auth: auth)..init()),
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
        home: const AppTextTheme(child: Scaffold(body: PassportPage())),
      ),
    ));
    await tester.pumpAndSettle();
    if (openRewards) await tap(tester, 'Rewards');
  }

  FilledButton button(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(find
          .ancestor(
              of: find.text(label).last,
              matching: find.byWidgetPredicate((w) => w is FilledButton))
          .first);

  /// From the tab: the first voucher of the first tier.
  Future<void> openSheet(WidgetTester tester, {bool agree = true}) async {
    await tap(tester, 'Redeem now');
    await tester.tap(find.text('Choose').first);
    await tester.pumpAndSettle();
    if (agree) await tap(tester, 'I agree to the T&C');
  }

  test('request ids are UUIDs the server accepts', () {
    final ids = {for (var i = 0; i < 100; i++) uuidV4()};
    expect(ids, hasLength(100));
    for (final id in ids) {
      expect(
          id,
          matches(RegExp(
              r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    }
  });

  testWidgets('guest: cost without a balance, sign in to redeem',
      (tester) async {
    await pump(tester, member: false);
    expect(find.text('500 pts'), findsOneWidget);
    expect(find.text('worth RM100'), findsOneWidget);
    expect(find.text('My vouchers'), findsNothing);
    expect(find.text('Points balance'), findsNothing);
    expect(server.count('appRewards'), 0);
    expect(server.requests.any((r) => r.containsKey('token')), isFalse);
    expect(analytics.events, ['open false']);
    await tester.ensureVisible(find.text('Sign in to redeem'));
    await tester.tap(find.text('Sign in to redeem'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('not enough points; T&C can be read', (tester) async {
    server.balance = 250;
    await pump(tester);
    expect(button(tester, '250 more pts to go').onPressed, isNull);
    expect(find.text('250 / 500 pts'), findsOneWidget);
    expect(find.text("What's inside? Find out when you claim it."),
        findsOneWidget);
    await tap(tester, 'View T&C');
    expect(find.text('Reward terms.\n\nGeneral terms.'), findsOneWidget);
    await tap(tester, 'Got it');
    expect(analytics.events, ['open true']);
  });

  testWidgets('enough points: no vouchers yet, or all claimed', (tester) async {
    server.hasItems = false;
    await pump(tester);
    expect(button(tester, 'Vouchers coming soon').onPressed, isNull);
    server
      ..hasItems = true
      ..soldOut = true;
    await pump(tester);
    expect(button(tester, 'All claimed — more coming soon').onPressed, isNull);
    expect(server.count('appRewardItems'), 0);
  });

  testWidgets('several tiers: all compact, each with its own state',
      (tester) async {
    server
      ..balance = 300
      ..second = true
      ..teaser = true;
    await pump(tester);
    expect(find.textContaining("What's inside?"), findsNothing); // No hero.
    expect(
        tester.widgetList<GiftRing>(find.byType(GiftRing)).map((r) => r.size),
        [88, 88]);
    expect(find.text('300 / 500 pts'), findsOneWidget);
    expect(find.text('Ready to claim!'), findsOneWidget);
    expect(find.text('300 / 200 pts'), findsNothing);
    expect(button(tester, '200 more pts to go').onPressed, isNull);
    expect(find.text('Revealing soon'), findsOneWidget);
    expect(tester.getTopLeft(find.text('worth RM100')).dy,
        lessThan(tester.getTopLeft(find.text('worth RM50')).dy));
    await tap(tester, 'Redeem now');
    expect(find.text('Choose your RM50 voucher'), findsOneWidget);
    expect(find.text('200 pts will be used'), findsOneWidget);
    expect(server.requests.last['reward_id'], '9');
  });

  testWidgets('scrolled down, the last button is clear of Travel Buddy',
      (tester) async {
    server.second = true;
    await pump(tester, size: const Size(360, 640));
    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, -5000));
    await tester.pumpAndSettle();
    const top = 640 - TravelBuddyFab.size - TravelBuddyFab.margin;
    expect(
        tester.getRect(find.byType(RewardButton).last).bottom, lessThan(top));
    expect(tester.getRect(find.text('Partner badges')).bottom, lessThan(top));
  });

  testWidgets('choose: list, "Only N left", details', (tester) async {
    server.left = [5, 6, 0];
    await pump(tester);
    await tap(tester, 'Redeem now');
    expect(find.text('Choose your RM100 voucher'), findsOneWidget);
    expect(find.text('Points balance: 520 pts'), findsOneWidget);
    expect(find.text('500 pts will be used'), findsOneWidget);
    expect(find.text('Test Cafe · Cafe'), findsOneWidget);
    expect(find.byIcon(Icons.local_cafe), findsOneWidget);
    expect(find.text('Only 5 left'), findsOneWidget);
    expect(find.textContaining('left'), findsOneWidget);
    expect(button(tester, 'Sold out').onPressed, isNull);

    await tap(tester, 'Coffee for two');
    for (final line in [
      'Show it at the counter.',
      'Use at the partner until 31 May 2027',
      'Reward terms.\n\nGeneral terms.',
    ]) {
      expect(find.text(line), findsOneWidget, reason: line);
    }
    await tap(tester, 'Choose'); // The sheet's.
    expect(find.text('Use 500 pts for Coffee for two at Test Cafe?'),
        findsOneWidget);
    expect(analytics.events,
        ['open true', 'tier 7', 'item 7 71', 'start 7 71 500']);
  });

  testWidgets('choose: the server has none, says why, or fails',
      (tester) async {
    server
      ..left = []
      ..itemsMessage = 'New vouchers arrive on Monday.';
    await pump(tester);
    await tap(tester, 'Redeem now');
    expect(find.text('New vouchers arrive on Monday.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    server
      ..left = [3]
      ..offline = true;
    await tap(tester, 'Redeem now');
    expect(find.textContaining("Couldn't load the vouchers"), findsOneWidget);
    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text('Coffee for two'), findsOneWidget);
  });

  testWidgets('redeem: T&C needed, success, balance everywhere, claim code',
      (tester) async {
    await pump(tester);
    await openSheet(tester, agree: false);
    expect(find.text("You'll collect it at our office."), findsOneWidget);
    expect(button(tester, 'Redeem').onPressed, isNull);
    await tap(tester, 'I agree to the T&C');
    await tap(tester, 'Redeem');

    expect(find.text('Your voucher is reserved!'), findsOneWidget);
    expect(find.text('−500 pts · New balance 20 pts'), findsOneWidget);
    expect(find.text('Test Bistro'), findsOneWidget);
    expect(find.text('Use at the partner until 30 Jun 2027'), findsOneWidget);
    expect(find.text('Collect at our office by 22 Jan 2027'), findsOneWidget);
    expect(find.text('Test Office'), findsOneWidget);
    expect(find.text('Mon – Fri · 9.00am - 6.00pm'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Copy claim code'));
    await tester.tap(find.byTooltip('Copy claim code'));
    await tester.pump();
    expect(clipboard, 'KLTG-AAAA-0001');
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tap(tester, 'Done');
    expect(find.text('20 pts'), findsNWidgets(2)); // Header and card.
    expect(button(tester, '480 more pts to go').onPressed, isNull);
    expect(server.requestIds, hasLength(1));
    final sent =
        server.requests.firstWhere((r) => r.containsKey('appRedeemReward'));
    expect(sent['agreed_terms'], '1');
    expect((sent['reward_id'], sent['item_id']), ('7', '71'));
    expect(analytics.events,
        ['open true', 'tier 7', 'start 7 71 500', 'redeemed 7 71 500']);
  });

  testWidgets('success: printed, stamped, skipped, on to My vouchers',
      (tester) async {
    final haptics = <Object?>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    const impact = 'HapticFeedbackType.mediumImpact';
    await pump(tester);
    await openSheet(tester);
    haptics.clear();
    await tester.tap(find.text('Redeem').last);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(QuizCelebration), findsNothing);
    expect(haptics, isNot(contains(impact)));
    await tester.pumpAndSettle();
    expect(find.byType(QuizCelebration), findsOneWidget);
    expect(haptics.where((h) => h == impact), hasLength(1));
    expect(find.text('RESERVED'), findsOneWidget);

    // Skipped: no confetti or haptic, everything there at once.
    await tester.tap(find.text('Replay'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(180, 700));
    await tester.pumpAndSettle();
    expect(find.byType(QuizCelebration), findsNothing);
    expect(haptics.where((h) => h == impact), hasLength(1));

    await tap(tester, 'View in My vouchers');
    expect(find.text('Collect by 22 Jan 2027'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('How to earn points'), findsOneWidget);
  });

  testWidgets('double tap sends one request; the sheet stays while waiting',
      (tester) async {
    await pump(tester);
    await openSheet(tester);
    server.hold = Completer();
    final at = tester.getCenter(find.text('Redeem').last);
    await tester.tapAt(at);
    await tester.tapAt(at);
    await tester.pump();
    await tester.tapAt(at);
    await tester.tapAt(const Offset(180, 20)); // Outside the sheet.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('I agree to the T&C'), findsOneWidget);
    server.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Your voucher is reserved!'), findsOneWidget);
    expect(server.requestIds, hasLength(1));
    expect(server.balance, 20);
  });

  testWidgets('lost answer: retry with the same id never pays twice',
      (tester) async {
    server.balance = 1200;
    await pump(tester);
    await openSheet(tester);
    server.loseAnswer = true;
    await tap(tester, 'Redeem');
    expect(find.textContaining("you won't be charged twice"), findsOneWidget);
    server.loseAnswer = false;

    // Even after closing the sheet.
    await tap(tester, 'Cancel');
    expect(find.textContaining('It may already be yours'), findsOneWidget);
    await tester.tap(find.text('Choose').first);
    await tester.pumpAndSettle();
    await tap(tester, 'I agree to the T&C');
    await tap(tester, 'Try again');
    expect(find.text('−500 pts · New balance 700 pts'), findsOneWidget);
    expect(server.requestIds, hasLength(2));
    expect(server.requestIds.toSet(), hasLength(1));
    expect(server.balance, 700);

    // A new attempt has a new id.
    await tap(tester, 'Done');
    await openSheet(tester);
    await tap(tester, 'Redeem');
    expect(server.requestIds.toSet(), hasLength(2));
    expect(server.balance, 200);
    expect(analytics.events, [
      'open true',
      'tier 7',
      'start 7 71 500',
      'failed 7 71 offline',
      'start 7 71 500',
      'redeemed 7 71 500',
      'tier 7',
      'start 7 71 500',
      'redeemed 7 71 500',
    ]);
  });

  testWidgets('lost answer: warned before choosing another voucher',
      (tester) async {
    server.balance = 1200;
    await pump(tester);
    await openSheet(tester);
    server.loseAnswer = true;
    await tap(tester, 'Redeem');
    server.loseAnswer = false;
    await tap(tester, 'Cancel');
    expect(find.textContaining('“Coffee for two”'), findsOneWidget);
    await tap(tester, 'My vouchers');
    expect(find.text('KLTG-AAAA-0001'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('“Coffee for two”'), findsNothing);
  });

  testWidgets('voucher runs out while choosing: told, list refreshed',
      (tester) async {
    await pump(tester);
    await openSheet(tester);
    server
      ..left = [0, 6]
      ..refuse = 'sold_out';
    await tap(tester, 'Redeem');
    expect(find.textContaining('has just run out'), findsOneWidget);
    expect(button(tester, 'Redeem').onPressed, isNull);
    await tap(tester, 'Cancel');
    expect(button(tester, 'Sold out').onPressed, isNull);
    expect(find.text('Choose'), findsOneWidget);
    expect(server.count('appRewardItems'), 2);
    expect(server.balance, 520);
    expect(analytics.events.last, 'failed 7 71 sold_out');
  });

  testWidgets('refused: not enough points, T&C', (tester) async {
    await pump(tester);
    await openSheet(tester);
    server.refuse = 'terms_not_agreed';
    await tap(tester, 'Redeem');
    expect(find.text('Please agree to the T&C first.'), findsOneWidget);
    server
      ..refuse = 'not_enough_points'
      ..balance = 480;
    await tap(tester, 'Try again');
    expect(find.text('You need 20 more pts to redeem this.'), findsOneWidget);
    await tap(tester, 'Cancel');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('20 more pts to go'), findsOneWidget);
    expect(find.text('480 pts'), findsNWidgets(2));
  });

  testWidgets('teaser only, then nothing at all', (tester) async {
    server
      ..live = false
      ..teaser = true;
    await pump(tester);
    expect(find.text('Mystery reward'), findsOneWidget);
    expect(find.text('Revealing soon'), findsOneWidget);
    expect(find.text('Redeem now'), findsNothing);
    expect(find.text('View T&C'), findsNothing);

    server.teaser = false;
    await pump(tester);
    expect(find.text('Rewards are coming soon — keep collecting points'),
        findsOneWidget);
    await tap(tester, 'Partner badges');
    expect(find.text('No partners yet'), findsOneWidget);
  });

  testWidgets('My vouchers: every status, city dates, office details',
      (tester) async {
    server.claims = [
      _Server.claim(4, 'reserved', title: 'One'),
      _Server.claim(3, 'collected', title: 'Two'),
      _Server.claim(2, 'expired', title: 'Three'),
      _Server.claim(1, 'cancelled', title: 'Four'),
    ];
    await pump(tester);
    await tap(tester, 'My vouchers');
    expect(find.text('KLTG-AAAA-0004'), findsOneWidget);
    expect(find.text('KLTG-AAAA-0003'), findsNothing);
    expect(find.text('Collect by 22 Jan 2027'), findsOneWidget);
    expect(find.text('Collected 14 Nov 2026'), findsOneWidget);
    expect(find.text('Not collected by 22 Jan 2027'), findsOneWidget);
    expect(find.text('Cancelled — points refunded'), findsOneWidget);
    expect(find.byType(Opacity), findsNWidgets(2));
    expect(tester.getTopLeft(find.text('One')).dy,
        lessThan(tester.getTopLeft(find.text('Four')).dy));

    final before = server.count('appMyVouchers');
    await tester.fling(find.text('Two'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(server.count('appMyVouchers'), before + 1);

    await tap(tester, 'Office details');
    expect(find.text('Test Office'), findsOneWidget);
    expect(find.text('Use at the partner until 30 Jun 2027'), findsOneWidget);
    expect(find.text('Call us'), findsOneWidget);
    await tap(tester, 'Open in Google Maps');
    expect(analytics.events.last, 'maps');
    await tap(tester, 'Call us');
    expect(analytics.events.last, 'call');
  });

  testWidgets('offline: saved lists to read, nothing to redeem',
      (tester) async {
    server.claims = [_Server.claim(1, 'reserved')];
    await pump(tester);
    await tap(tester, 'My vouchers');

    server.offline = true;
    await pump(tester);
    expect(find.text("You're offline. Showing the last saved rewards."),
        findsOneWidget);
    expect(button(tester, 'Go online to redeem').onPressed, isNull);
    expect(find.textContaining('520'), findsNothing); // No old balance.
    await tap(tester, 'My vouchers');
    expect(find.text('KLTG-AAAA-0001'), findsOneWidget);
    expect(find.text("You're offline. Showing your last saved vouchers."),
        findsOneWidget);
  });

  testWidgets('server fails with nothing saved: error and retry',
      (tester) async {
    server.offline = true;
    await pump(tester);
    expect(find.textContaining("Couldn't load the rewards"), findsOneWidget);
    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text('Redeem now'), findsOneWidget);
  });

  testWidgets('session ends under the sheet: closed, guest again',
      (tester) async {
    await pump(tester);
    await openSheet(tester);
    await tap(tester, 'View T&C');
    // The view model listens since setUp, outside the test's fake clock.
    await tester.runAsync(() async {
      authRepository.expired.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text('I agree to the T&C'), findsNothing);
    expect(find.text('Sign in to redeem'), findsOneWidget);
  });

  testWidgets('points history: spent, earned, more pages, offline',
      (tester) async {
    await pump(tester);
    await tap(tester, 'Points history');
    expect(analytics.events.last, 'history');
    expect(find.text('Points balance: 520 pts'), findsOneWidget);
    expect(find.text('Reward redeemed'), findsOneWidget);
    expect(find.byIcon(Icons.redeem), findsOneWidget);
    expect(find.text('−500 pts'), findsOneWidget);
    expect(find.text('23 Dec 2026'), findsOneWidget);
    await tap(tester, 'Show more');
    expect(find.text('+20 pts'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);

    server.offline = true;
    await pump(tester);
    await tap(tester, 'Points history');
    expect(find.text("You're offline. Showing your last saved points history."),
        findsOneWidget);
    expect(find.text('−500 pts'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);
    expect(find.textContaining('520'), findsNothing); // No old balance.
  });

  testWidgets('points history: nothing saved, then a failed older page',
      (tester) async {
    await pump(tester);
    server.offline = true;
    await tap(tester, 'Points history');
    expect(find.textContaining("Couldn't load your points history"),
        findsOneWidget);
    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text('−500 pts'), findsOneWidget);
    server.offline = true;
    await tap(tester, 'Show more');
    expect(find.text('−500 pts'), findsOneWidget);
    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text('+20 pts'), findsOneWidget);
  });

  testWidgets('Passport Complete opens the rewards', (tester) async {
    server.allStamps = true;
    await pump(tester, openRewards: false);
    expect(find.text('Rewards'), findsNWidgets(2));
    await tap(tester, 'Rewards'); // The card's button is the last one.
    expect(find.text('How to earn points'), findsOneWidget);
  });

  for (final (scale, brightness) in [
    (1.0, Brightness.dark),
    (1.3, Brightness.light),
    (2.0, Brightness.light),
  ]) {
    testWidgets('fits a 320 px phone at ${scale}x, ${brightness.name}',
        (tester) async {
      server
        ..balance = 900
        ..second = true
        ..teaser = true
        ..claims = [
          _Server.claim(4, 'reserved'),
          _Server.claim(3, 'collected'),
          _Server.claim(2, 'cancelled'),
        ];
      await pump(tester,
          textScale: scale, brightness: brightness, size: const Size(320, 640));
      await tap(tester, 'Redeem now');
      await tap(tester, 'Coffee for two');
      await tap(tester, 'Choose');
      await tap(tester, 'I agree to the T&C');
      await tap(tester, 'Redeem');
      await tap(tester, 'View in My vouchers');
      await tap(tester, 'Office details');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, 'Points history');
      expect(tester.takeException(), isNull);
    });
  }
}
