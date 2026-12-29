import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/daily_quiz.dart';
import 'package:kltheguide/data/repositories/quiz_repository.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

enum DailyQuizStatus {
  loading,
  ready,

  /// Not enough questions on the server: the Home card is hidden.
  notReady,
  failed,
}

/// Today's quiz for the Home card. Follows [AuthViewModel]: a sign-in
/// loads it, a sign-out drops it, and guests never cause a request.
///
/// The quiz screen has its own `QuizPlayViewModel` and hands every state it
/// gets from the server to [update].
class DailyQuizViewModel extends ChangeNotifier {
  DailyQuizViewModel({
    required QuizRepository repository,
    required AuthViewModel auth,
  })  : _repository = repository,
        _auth = auth;

  final QuizRepository _repository;
  final AuthViewModel _auth;

  bool _wasMember = false;
  bool _disposed = false;
  int _generation = 0;

  DailyQuizStatus status = DailyQuizStatus.loading;

  /// Set while [status] is ready, and kept during a reload.
  DailyQuiz? quiz;

  void init() {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  void _onAuthChanged() {
    final member = _auth.isAuthenticated;
    if (member == _wasMember) return;
    _wasMember = member;
    _generation++;
    quiz = null;
    status = DailyQuizStatus.loading;
    _notify();
    if (member) refresh();
  }

  /// Asks the server again (pull-to-refresh, app resume, quiz closed). A
  /// failure drops the old quiz: it may be yesterday's.
  Future<void> refresh() async {
    if (!_auth.isAuthenticated) return;
    final generation = ++_generation;
    final result = await _repository.getToday();
    if (_disposed || generation != _generation) return;
    switch (result) {
      case Ok(:final value):
        quiz = value;
        status = DailyQuizStatus.ready;
      case Error(:final error):
        quiz = null;
        status = error is QuizNotReadyException
            ? DailyQuizStatus.notReady
            : DailyQuizStatus.failed;
    }
    _notify();
  }

  /// [refresh] from the card's error state, showing the loading state.
  Future<void> retry() {
    status = DailyQuizStatus.loading;
    _notify();
    return refresh();
  }

  /// Takes a newer state the quiz screen just got from the server.
  void update(DailyQuiz value) {
    if (_disposed || !_auth.isAuthenticated) return;
    _generation++;
    quiz = value;
    status = DailyQuizStatus.ready;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
