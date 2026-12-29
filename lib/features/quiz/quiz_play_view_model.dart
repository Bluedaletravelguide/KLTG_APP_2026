import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/daily_quiz.dart';
import 'package:kltheguide/data/repositories/quiz_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_exception.dart';

enum QuizPlayStatus {
  loading,

  /// Not enough questions on the server.
  notReady,

  /// [QuizPlayViewModel.error] says why.
  failed,
  playing,

  /// Showing the result.
  finished,
}

/// The quiz screen: today's quiz from the server, one answer at a time.
///
/// The server decides everything that counts (right or wrong, the day, the
/// points); this only keeps what is on screen.
class QuizPlayViewModel extends ChangeNotifier {
  QuizPlayViewModel({
    required QuizRepository repository,
    AnalyticsService? analytics,
    this.onQuiz,
    this.onCompleted,
  })  : _repository = repository,
        _analytics = analytics;

  final QuizRepository _repository;
  final AnalyticsService? _analytics;

  /// Told about every quiz state from the server (updates the Home card).
  final ValueChanged<DailyQuiz>? onQuiz;

  /// Told when the last question is solved, with the new points balance if
  /// the server sent it.
  final ValueChanged<int?>? onCompleted;

  bool _disposed = false;

  QuizPlayStatus status = QuizPlayStatus.loading;
  Exception? error;
  DailyQuiz? quiz;

  /// The question on screen.
  int index = 0;

  /// Wrong picks on this question.
  Set<String> wrongOptions = const {};

  /// The right option, once found.
  String? solvedOption;
  String explanation = '';

  /// The option being checked by the server; no other can be tapped.
  String? sendingOption;

  /// Set once the quiz is completed.
  QuizResult? result;

  /// Whether it was completed on this screen, not before.
  bool completedNow = false;

  /// Whether the week on the result screen is still being reloaded.
  bool weekLoading = false;

  /// [quiz] including today as played, for the result screen's dots; null
  /// while unknown.
  DailyQuiz? get completedQuiz => (quiz?.isCompleted ?? false) ? quiz : null;

  QuizQuestion get question => quiz!.questions[index];
  int get questionCount => quiz!.questions.length;
  bool get isSolved => solvedOption != null;
  bool get isLastQuestion => index == questionCount - 1;

  /// Whether leaving now would leave the quiz unfinished.
  bool get isUnfinished =>
      status == QuizPlayStatus.playing && result == null;

  /// Loads today's quiz, at the question the member had reached.
  Future<void> load() async {
    status = QuizPlayStatus.loading;
    error = null;
    _notify();
    final loaded = await _repository.getToday();
    if (_disposed) return;
    switch (loaded) {
      case Ok(:final value):
        quiz = value;
        result = value.result;
        if (value.isCompleted) {
          status = QuizPlayStatus.finished;
        } else {
          _showQuestion(value.currentIndex);
          status = QuizPlayStatus.playing;
          if (!value.isStarted) {
            _analytics?.logQuizStart(challengeDay: value.challengeDay);
          }
        }
        onQuiz?.call(value);
      case Error(:final error):
        this.error = error;
        status = error is QuizNotReadyException
            ? QuizPlayStatus.notReady
            : QuizPlayStatus.failed;
    }
    _notify();
  }

  /// Whether [option] can be tapped now.
  bool canPick(String option) =>
      status == QuizPlayStatus.playing &&
      sendingOption == null &&
      !isSolved &&
      !wrongOptions.contains(option);

  /// Sends [option]. Returns the error to show, or null. After a network
  /// failure the option can simply be tapped again.
  Future<Exception?> pick(String option) async {
    if (!canPick(option)) return null;
    sendingOption = option;
    _notify();
    final sent = await _repository.answer(
        playId: quiz!.playId, index: index, option: option);
    if (_disposed) return null;
    sendingOption = null;

    switch (sent) {
      case Ok(:final value):
        if (!value.correct && value.currentIndex > index) {
          // Already solved: the answer to an earlier try was lost on the
          // way. Continue where the server is.
          await load();
          return null;
        }
        _applyAnswer(option, value);
        _notify();
        return null;
      case Error(:final error):
        if (error is ApiException && error.statusCode == 409) {
          // Out of step with the server (e.g. past midnight, a new day).
          await load();
        } else {
          _notify();
        }
        return error;
    }
  }

  void _applyAnswer(String option, QuizAnswer answer) {
    wrongOptions = answer.wrongOptions;
    _analytics?.logQuizAnswer(
      correct: answer.correct,
      attempt: answer.wrongOptions.length + (answer.correct ? 1 : 0),
      question: index + 1,
    );
    if (!answer.correct) return;

    solvedOption = option;
    explanation = answer.explanation;
    final completed = answer.result;
    if (completed == null) return;

    result = completed;
    completedNow = true;
    _analytics?.logQuizComplete(
      challengeDay: completed.challengeDay,
      score: completed.score,
      points: completed.points.total,
    );
    if (completed.points.hasBonus) {
      _analytics?.logQuizBonus(
          day: completed.challengeDay, points: completed.points.bonus);
    }
    onCompleted?.call(answer.balance);
    reloadWeek();
  }

  /// Gets the week with today filled and the next bonus, which the answer
  /// doesn't include.
  Future<void> reloadWeek() async {
    weekLoading = true;
    _notify();
    final loaded = await _repository.getToday();
    if (_disposed) return;
    weekLoading = false;
    if (loaded case Ok(:final value)) {
      onQuiz?.call(value);
      // Past midnight this is already the next day's quiz.
      if (value.playId == quiz?.playId) quiz = value;
    }
    _notify();
  }

  /// After a solved question: the next one, or the result.
  void next() {
    if (!isSolved) return;
    if (result != null) {
      status = QuizPlayStatus.finished;
    } else if (!isLastQuestion) {
      _showQuestion(index + 1);
    }
    _notify();
  }

  void _showQuestion(int i) {
    index = i;
    wrongOptions = question.wrongOptions;
    solvedOption = null;
    explanation = '';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
