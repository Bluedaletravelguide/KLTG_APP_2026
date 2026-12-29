import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/repositories/points_repository.dart';
import 'package:kltheguide/data/repositories/quiz_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/passport/points_view_model.dart';
import 'package:kltheguide/features/quiz/daily_quiz_view_model.dart';
import 'package:kltheguide/features/quiz/widgets/home_quiz_card.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_celebration.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

const _member = Member(
  displayName: 'Aisyah',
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
  @override
  Stream<void> get sessionExpired => const Stream.empty();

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
  Future<void> logQuizStart({required int challengeDay}) async =>
      events.add('start $challengeDay');

  @override
  Future<void> logQuizAnswer({
    required bool correct,
    required int attempt,
    required int question,
  }) async =>
      events.add('answer q$question ${correct ? 'right' : 'wrong'} $attempt');

  @override
  Future<void> logQuizComplete({
    required int challengeDay,
    required int score,
    required int points,
  }) async =>
      events.add('complete $challengeDay $score $points');

  @override
  Future<void> logQuizBonus({required int day, required int points}) async =>
      events.add('bonus $day $points');
}

/// Answers like `backend/app-api.php`. The right option is always `a`.
class _Server {
  _Server({this.challengeDay = 1, this.todayWeekday = 2});

  final int challengeDay;

  /// Monday = 0.
  final int todayWeekday;

  int index = 0;
  int score = 0;
  int previousBalance = 100;
  final List<List<String>> wrong = [[], [], []];

  bool offline = false;
  bool notReady = false;

  /// Processes the next answer but loses the response.
  bool loseNextAnswer = false;

  /// Holds back answers until completed.
  Completer<void>? hold;

  final List<Map<String, String>> requests = [];
  int count(String action) =>
      requests.where((r) => r.containsKey(action)).length;

  int get bonus => switch (challengeDay) { 3 => 20, 7 => 50, _ => 0 };
  bool get completed => index == 3;
  int get balance => previousBalance + (completed ? 10 + bonus : 0);
  Map<String, int> get _points =>
      {'base': 10, 'bonus': bonus, 'total': 10 + bonus};

  Future<http.Response> handle(http.Request request) async {
    final f = request.bodyFields;
    requests.add(f);
    if (offline) throw http.ClientException('offline');
    if (f.containsKey('appPointsBalance')) {
      return _json({'ok': true, 'balance': balance});
    }
    if (f.containsKey('appQuizToday')) {
      return notReady
          ? _json({'ok': false, 'error': 'Not ready'}, 503)
          : _json(_today());
    }
    if (hold != null) await hold!.future;
    final body = _answer(int.parse(f['index']!), f['option']!);
    if (loseNextAnswer) {
      loseNextAnswer = false;
      throw http.ClientException('connection reset');
    }
    return _json(body);
  }

  Map<String, Object?> _today() => {
        'ok': true,
        'status': completed ? 'completed' : 'in_progress',
        'play_id': 7,
        'challenge_day': challengeDay,
        'days_played': challengeDay - 1 + (completed ? 1 : 0),
        'week': [
          for (var d = 0; d < 7; d++)
            {
              'date': '2026-12-${21 + d}',
              'played': d < challengeDay - 1 || (d == todayWeekday && completed),
              'is_today': d == todayWeekday,
            },
        ],
        'current_index': index,
        'today_points': _points,
        'next_bonus': challengeDay >= 7
            ? null
            : {'day': challengeDay < 3 ? 3 : 7, 'points': challengeDay < 3 ? 20 : 50},
        'questions': [
          for (var q = 0; q < 3; q++)
            {
              'question': 'Question text ${q + 1}?',
              'options': {'a': 'Right', 'b': 'Bee', 'c': 'Sea', 'd': 'Dee'},
              'category': 'KL Heritage',
              'image': null,
              'wrong_options': wrong[q],
            },
        ],
        'result': completed
            ? {
                'score': score,
                'total_questions': 3,
                'challenge_day': challengeDay,
                'points': _points,
              }
            : null,
      };

  Map<String, Object?> _answer(int q, String option) {
    final correct = option == 'a';
    if (q == index) {
      if (correct) {
        if (wrong[q].isEmpty) score++;
        index++;
      } else {
        wrong[q].add(option);
      }
    }
    return {
      'ok': true,
      'correct': correct,
      'explanation': correct ? 'Because ${q + 1}.' : null,
      'wrong_options': wrong[q],
      'current_index': index,
      'completed': completed,
      if (completed) ...{
        'score': score,
        'total_questions': 3,
        'challenge_day': challengeDay,
        'points': _points,
        'balance': balance,
      },
    };
  }

  static http.Response _json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body), status,
      headers: {'content-type': 'application/json; charset=utf-8'});
}

void main() {
  late AuthViewModel auth;
  late _FakeAnalytics analytics;

  setUp(() {
    auth = AuthViewModel(_FakeAuthRepository())..continueAsGuest();
    analytics = _FakeAnalytics();
  });

  Future<void> pump(
    WidgetTester tester,
    _Server server, {
    bool member = true,
    Size size = const Size(360, 800),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (member) await auth.loginWithGoogle();
    final api = ApiClient(httpClient: MockClient(server.handle))
      ..authToken = member ? 't' : null;
    // A new app each time, as after closing it.
    await tester.pumpWidget(MultiProvider(
      key: UniqueKey(),
      providers: [
        ChangeNotifierProvider.value(value: auth),
        Provider<AnalyticsService>.value(value: analytics),
        Provider(create: (_) => QuizRepository(apiClient: api)),
        ChangeNotifierProvider(
            create: (c) =>
                DailyQuizViewModel(repository: c.read(), auth: auth)..init()),
        ChangeNotifierProvider(
            create: (_) => PointsViewModel(
                repository: PointsRepository(apiClient: api), auth: auth)
              ..init()),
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
          body: SingleChildScrollView(
              child: member ? const HomeQuizCard() : const GuestQuizCard()),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> solve(WidgetTester tester, {String then = 'Next question'}) async {
    await tap(tester, 'A. Right');
    await tap(tester, then);
  }

  testWidgets('guest: teaser and Sign in, no request', (tester) async {
    final server = _Server();
    await pump(tester, server, member: false);
    expect(
        find.text('Play a 3-question KL quiz every day and earn points. '
            'Sign in free to play.'),
        findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('not enough questions: the card is hidden', (tester) async {
    await pump(tester, _Server()..notReady = true);
    expect(find.text('Daily KL Quiz'), findsNothing);
    expect(tester.getSize(find.byType(HomeQuizCard)).height, 0);
  });

  testWidgets('server down: error with retry, no quiz', (tester) async {
    final server = _Server()..offline = true;
    await pump(tester, server);
    expect(find.textContaining("Couldn't load today's quiz"), findsOneWidget);
    expect(find.textContaining('pts'), findsNothing);

    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text("Play today's quiz"), findsOneWidget);
    expect(find.text('+10 pts'), findsOneWidget);
  });

  testWidgets('first play: wrong then right, result, card shows done',
      (tester) async {
    final server = _Server();
    await pump(tester, server);
    await tap(tester, "Play today's quiz");
    expect(find.text('Question 1 of 3 · KL Heritage'), findsOneWidget);
    expect(find.text('+10 pts'), findsOneWidget);

    await tap(tester, 'B. Bee');
    expect(find.text('Not quite — try again.'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNWidgets(2)); // top bar and option
    expect(find.textContaining('Spot on!'), findsNothing);
    expect(find.text('Next question'), findsNothing);

    // The wrong option can't be tapped again.
    await tap(tester, 'B. Bee');
    expect(server.count('appQuizAnswer'), 1);

    await tap(tester, 'A. Right');
    expect(find.text('Not quite — try again.'), findsNothing);
    expect(find.text('Spot on! Because 1.', findRichText: true),
        findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    // Solved: the others are locked.
    await tap(tester, 'C. Sea');
    expect(server.count('appQuizAnswer'), 2);

    await tap(tester, 'Next question');
    expect(find.text('Question 2 of 3 · KL Heritage'), findsOneWidget);
    await solve(tester);
    await solve(tester, then: 'See result');

    expect(find.text('2 of 3 on the first try'), findsOneWidget);
    expect(find.text('+10 pts'), findsNWidgets(2)); // badge and result
    expect(find.text('110 pts'), findsOneWidget);
    expect(find.text('Play 2 more days this week for +20 at Day 3'),
        findsOneWidget);
    expect(find.byType(QuizCelebration), findsNothing);

    await tap(tester, 'Back to Home');
    expect(find.text('Done for today ✓'), findsOneWidget);
    expect(find.text('Come back tomorrow for a new quiz.'), findsOneWidget);
    expect(analytics.events, [
      'start 1',
      'answer q1 wrong 1',
      'answer q1 right 2',
      'answer q2 right 1',
      'answer q3 right 1',
      'complete 1 2 10',
    ]);
  });

  testWidgets('double tap sends one answer', (tester) async {
    final server = _Server()..hold = Completer();
    await pump(tester, server);
    await tap(tester, "Play today's quiz");
    await tester.tap(find.text('B. Bee'));
    await tester.tap(find.text('B. Bee'));
    await tester.pump();
    await tester.tap(find.text('A. Right'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    server.hold!.complete();
    await tester.pumpAndSettle();
    expect(server.count('appQuizAnswer'), 1);
    expect(find.text('Not quite — try again.'), findsOneWidget);
  });

  testWidgets('offline while answering: snackbar, then retry works',
      (tester) async {
    final server = _Server();
    await pump(tester, server);
    await tap(tester, "Play today's quiz");
    server.offline = true;
    await tap(tester, 'A. Right');
    expect(find.text('No internet connection. Please try again.'),
        findsOneWidget);
    expect(find.text('Next question'), findsNothing);
    server.offline = false;
    await tap(tester, 'Try again');
    expect(find.text('Next question'), findsOneWidget);
  });

  testWidgets('lost answer, then another option: moves on with the server',
      (tester) async {
    final server = _Server()..loseNextAnswer = true;
    await pump(tester, server);
    await tap(tester, "Play today's quiz");
    await tap(tester, 'A. Right');
    await tap(tester, 'B. Bee');
    expect(find.text('Question 2 of 3 · KL Heritage'), findsOneWidget);
    expect(find.text('Not quite — try again.'), findsNothing);
  });

  testWidgets('leave mid-quiz: confirm; reopening keeps the wrong options',
      (tester) async {
    final server = _Server();
    await pump(tester, server);
    await tap(tester, "Play today's quiz");
    await solve(tester);
    await tap(tester, 'C. Sea');

    await tester.tap(find.byTooltip('Close quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Leave the quiz?'), findsOneWidget);
    await tap(tester, 'Keep playing');
    expect(find.text('C. Sea'), findsOneWidget);
    await tester.binding.handlePopRoute(); // Android back
    await tester.pumpAndSettle();
    await tap(tester, 'Leave');
    expect(find.text('Continue'), findsOneWidget);

    await pump(tester, server); // the app was closed
    await tap(tester, 'Continue');
    expect(find.text('Question 2 of 3 · KL Heritage'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNWidgets(2));
    await tap(tester, 'C. Sea');
    expect(server.count('appQuizAnswer'), 2);
    expect(analytics.events.where((e) => e.startsWith('start')), hasLength(1));
  });

  testWidgets('Day 3: bonus split, celebration, bonus event', (tester) async {
    await pump(tester, _Server(challengeDay: 3));
    expect(find.text('+30 pts'), findsOneWidget);
    expect(find.text('Day 3 bonus +20'), findsOneWidget);
    await tap(tester, "Play today's quiz");
    await solve(tester);
    await solve(tester);
    await solve(tester, then: 'See result');
    expect(find.text('+10 pts'), findsOneWidget);
    expect(find.text('Day 3 bonus +20'), findsOneWidget);
    expect(find.text('130 pts'), findsOneWidget);
    expect(find.text('Play 4 more days this week for +50 at Day 7'),
        findsOneWidget);
    expect(find.byType(QuizCelebration), findsOneWidget);
    expect(analytics.events.last, 'bonus 3 20');
  });

  testWidgets('completed on Sunday: new week tomorrow', (tester) async {
    final server = _Server(challengeDay: 2, todayWeekday: 6)..index = 3;
    await pump(tester, server);
    expect(find.text('Done for today ✓'), findsOneWidget);
    expect(find.text('A new week starts tomorrow at Day 1.'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('fits 320 wide with 1.5x text (${brightness.name})',
        (tester) async {
      await pump(tester, _Server(challengeDay: 3),
          size: const Size(320, 640), textScale: 1.5, brightness: brightness);
      await tap(tester, "Play today's quiz");
      await tap(tester, 'B. Bee');
      await solve(tester);
      await solve(tester);
      await solve(tester, then: 'See result');
      expect(find.text('Back to Home'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
