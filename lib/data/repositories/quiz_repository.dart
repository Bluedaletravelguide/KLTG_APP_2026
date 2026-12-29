import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/daily_quiz.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/api_exception.dart';

/// The server doesn't have enough questions for a quiz today.
class QuizNotReadyException implements Exception {
  const QuizNotReadyException();

  @override
  String toString() => 'QuizNotReadyException';
}

/// The daily quiz (`appQuizToday`, `appQuizAnswer`). Members only: without
/// a session, calls fail with a 401 [ApiException] and nothing is sent.
///
/// Not cached: the server answers `no-store`, and it alone decides the day,
/// the progress and the points.
class QuizRepository {
  QuizRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  /// Today's quiz with the member's progress. Fails with
  /// [QuizNotReadyException] when there aren't enough questions.
  Future<Result<DailyQuiz>> getToday() async =>
      (await _send({'appQuizToday': 'true'}, notReadyStatus: 503))
          .map(DailyQuiz.fromJson);

  /// Sends one pick (`a`–`d`) for question [index]. Safe to send again
  /// after a network failure: the server never counts a pick twice.
  Future<Result<QuizAnswer>> answer({
    required int playId,
    required int index,
    required String option,
  }) async =>
      (await _send({
        'appQuizAnswer': 'true',
        'play_id': '$playId',
        'index': '$index',
        'option': option,
      }))
          .map(QuizAnswer.fromJson);

  /// POSTs with the token and checks the `{"ok": ...}` envelope. A failure
  /// carries the server's `error` message as-is, and the HTTP status.
  Future<Result<JsonMap>> _send(
    Map<String, String> fields, {
    int? notReadyStatus,
  }) async {
    if (!_api.hasAuthToken) {
      return const Result.error(ApiException(
          ApiErrorKind.http, 'Please sign in first.',
          statusCode: 401));
    }
    final ApiResponse response;
    switch (await _api.postRaw(fields)) {
      case Ok(:final value):
        response = value;
      case Error(:final error):
        return Result.error(error);
    }

    final decoded = ApiClient.decodeJson(response.body).valueOrNull;
    final json = decoded is Map ? decoded.cast<String, dynamic>() : null;
    if (response.isSuccess && json != null && jsonBool(json['ok'])) {
      return Result.ok(json);
    }
    // A database or hosting outage is a 503 too, but without the quiz's
    // own `ok: false`.
    if (response.statusCode == notReadyStatus &&
        json != null &&
        json.containsKey('ok')) {
      return const Result.error(QuizNotReadyException());
    }
    final serverMessage = json?['error']?.toString() ?? '';
    return Result.error(ApiException(
      response.isSuccess ? ApiErrorKind.server : ApiErrorKind.http,
      serverMessage.isNotEmpty
          ? serverMessage
          : json == null
              ? 'Unexpected response from server (HTTP ${response.statusCode}).'
              : 'Request failed (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
    ));
  }
}
