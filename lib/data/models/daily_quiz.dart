import 'package:kltheguide/core/json.dart';

/// Points split into the daily base and the Day 3 / Day 7 bonus. Always the
/// server's numbers.
class QuizPoints {
  const QuizPoints({
    required this.base,
    required this.bonus,
    required this.total,
  });

  final int base;
  final int bonus;
  final int total;

  bool get hasBonus => bonus > 0;

  factory QuizPoints.fromJson(JsonMap json) => QuizPoints(
        base: _int(json, 'base'),
        bonus: _int(json, 'bonus'),
        total: _int(json, 'total'),
      );
}

/// One day of the Monday–Sunday week, for the 7 dots.
class QuizWeekDay {
  const QuizWeekDay({
    required this.date,
    required this.played,
    required this.isToday,
  });

  final DateTime date;

  /// That day's quiz was completed.
  final bool played;
  final bool isToday;

  factory QuizWeekDay.fromJson(JsonMap json) => QuizWeekDay(
        date: DateTime.parse(jsonString(json, 'date')),
        played: jsonBool(json['played']),
        isToday: jsonBool(json['is_today']),
      );
}

/// The next bonus the member can still reach this week.
class QuizNextBonus {
  const QuizNextBonus({required this.day, required this.points});

  /// The challenge day it is given on (3 or 7).
  final int day;
  final int points;

  factory QuizNextBonus.fromJson(JsonMap json) =>
      QuizNextBonus(day: _int(json, 'day'), points: _int(json, 'points'));
}

class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.category,
    required this.image,
    required this.wrongOptions,
  });

  final String question;

  /// Answer texts by key (`a`–`d`), in order.
  final Map<String, String> options;

  /// Empty when the question has none.
  final String category;
  final String image;

  /// Options already picked and wrong.
  final Set<String> wrongOptions;

  factory QuizQuestion.fromJson(JsonMap json) {
    final options = jsonObject(json['options'], 'Quiz options');
    return QuizQuestion(
      question: jsonString(json, 'question'),
      options: {
        for (final e in options.entries) e.key: (e.value ?? '').toString(),
      },
      category: jsonString(json, 'category'),
      image: jsonString(json, 'image'),
      wrongOptions: _strings(json['wrong_options']),
    );
  }
}

/// A completed quiz.
class QuizResult {
  const QuizResult({
    required this.score,
    required this.totalQuestions,
    required this.challengeDay,
    required this.points,
  });

  /// Questions right on the first try.
  final int score;
  final int totalQuestions;

  /// Which day of the weekly challenge it was (1–7).
  final int challengeDay;

  /// Points actually awarded.
  final QuizPoints points;

  factory QuizResult.fromJson(JsonMap json) => QuizResult(
        score: _int(json, 'score'),
        totalQuestions: _int(json, 'total_questions'),
        challengeDay: _int(json, 'challenge_day'),
        points: QuizPoints.fromJson(jsonObject(json['points'], 'Quiz points')),
      );
}

/// Today's quiz (`appQuizToday`). Days, points and progress all come from
/// the server; a missing number is an error, never a made-up 0.
class DailyQuiz {
  const DailyQuiz({
    required this.playId,
    required this.challengeDay,
    required this.daysPlayed,
    required this.week,
    required this.currentIndex,
    required this.todayPoints,
    required this.nextBonus,
    required this.questions,
    required this.result,
  });

  final int playId;
  final int challengeDay;

  /// Days completed this week.
  final int daysPlayed;
  final List<QuizWeekDay> week;

  /// The question to continue with.
  final int currentIndex;

  /// What today's quiz is worth.
  final QuizPoints todayPoints;

  /// Null when no bonus can be reached any more this week.
  final QuizNextBonus? nextBonus;
  final List<QuizQuestion> questions;

  /// Null until today's quiz is completed.
  final QuizResult? result;

  bool get isCompleted => result != null;

  /// Whether any question has been answered yet.
  bool get isStarted =>
      isCompleted ||
      currentIndex > 0 ||
      questions.any((q) => q.wrongOptions.isNotEmpty);

  /// How many more days to play for [nextBonus]: the difference between
  /// two server numbers (the server doesn't send it).
  int? get daysToNextBonus {
    final bonus = nextBonus;
    return bonus == null ? null : bonus.day - daysPlayed;
  }

  factory DailyQuiz.fromJson(JsonMap json) {
    final completed = jsonString(json, 'status') == 'completed';
    final questions =
        jsonObjectList(json['questions']).map(QuizQuestion.fromJson).toList();
    final index = _int(json, 'current_index');
    if (questions.isEmpty ||
        (!completed && (index < 0 || index >= questions.length))) {
      throw const FormatException('Quiz had no current question');
    }
    final bonus = json['next_bonus'];
    return DailyQuiz(
      playId: _int(json, 'play_id'),
      challengeDay: _int(json, 'challenge_day'),
      daysPlayed: _int(json, 'days_played'),
      week: jsonObjectList(json['week']).map(QuizWeekDay.fromJson).toList(),
      currentIndex: index,
      todayPoints: QuizPoints.fromJson(
          jsonObject(json['today_points'], 'Quiz points today')),
      nextBonus: bonus is Map
          ? QuizNextBonus.fromJson(bonus.cast<String, dynamic>())
          : null,
      questions: questions,
      result: completed
          ? QuizResult.fromJson(jsonObject(json['result'], 'Quiz result'))
          : null,
    );
  }
}

/// The server's answer to one tap (`appQuizAnswer`).
class QuizAnswer {
  const QuizAnswer({
    required this.correct,
    required this.explanation,
    required this.wrongOptions,
    required this.currentIndex,
    required this.result,
    required this.balance,
  });

  final bool correct;

  /// Only sent once the question is solved.
  final String explanation;

  /// Every wrong pick so far on this question.
  final Set<String> wrongOptions;

  /// The question the server is at now.
  final int currentIndex;

  /// Set when this answer completed the quiz.
  final QuizResult? result;

  /// The new points balance; null if the server couldn't read it.
  final int? balance;

  factory QuizAnswer.fromJson(JsonMap json) => QuizAnswer(
        correct: jsonBool(json['correct']),
        explanation: jsonString(json, 'explanation').trim(),
        wrongOptions: _strings(json['wrong_options']),
        currentIndex: _int(json, 'current_index'),
        result:
            jsonBool(json['completed']) ? QuizResult.fromJson(json) : null,
        balance: _intOrNull(json['balance']),
      );
}

int? _intOrNull(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value');

int _int(JsonMap json, String key) =>
    _intOrNull(json[key]) ??
    (throw FormatException('Quiz "$key" missing or not a number'));

Set<String> _strings(Object? value) =>
    value is List ? value.map((e) => '$e').toSet() : const {};
