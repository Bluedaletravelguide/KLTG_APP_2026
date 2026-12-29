import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/core/uuid.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/data/repositories/reward_repository.dart';
import 'package:kltheguide/data/repositories/stamp_repository.dart'
    show PassportFeed;
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/passport/points_view_model.dart';

enum RewardsStatus { loading, ready, failed }

enum RedeemProblem {
  notEnoughPoints,
  soldOut,
  termsNotAgreed,

  /// The tier or voucher was closed or withdrawn.
  unavailable,

  /// No clear answer: the voucher may have been reserved. Trying again is
  /// safe, as it sends the same request id.
  noAnswer,

  /// Anything else the server refused.
  other,
}

/// Why the last redeem gave no voucher.
class RedeemFailure {
  const RedeemFailure(this.problem, {this.message = '', this.pointsNeeded});

  final RedeemProblem problem;

  /// The server's own text, or empty.
  final String message;
  final int? pointsNeeded;

  bool get canRetry => switch (problem) {
        RedeemProblem.noAnswer ||
        RedeemProblem.termsNotAgreed ||
        RedeemProblem.other =>
          true,
        _ => false,
      };
}

/// The Rewards tab: the tiers, what the member can redeem, and redeeming a
/// chosen voucher.
///
/// Follows [AuthViewModel] (guests get the public list) and
/// [PointsViewModel]: when the balance changes elsewhere, the server is
/// asked again what can be redeemed.
class RewardsViewModel extends ChangeNotifier {
  RewardsViewModel({
    required RewardRepository repository,
    required AuthViewModel auth,
    required PointsViewModel points,
    AnalyticsService? analytics,
  })  : _repository = repository,
        _auth = auth,
        _points = points,
        _analytics = analytics {
    _authStatus = _auth.status;
    _auth.addListener(_onAuthChanged);
    _points.addListener(_onPointsChanged);
  }

  final RewardRepository _repository;
  final AuthViewModel _auth;
  final PointsViewModel _points;
  final AnalyticsService? _analytics;

  late AuthStatus _authStatus;
  bool _disposed = false;
  bool _opened = false;

  /// Bumped when the session changes, to drop answers for the old one.
  int _session = 0;
  int _run = 0;

  RewardsStatus status = RewardsStatus.loading;

  /// Set while [status] is ready, and kept during a reload.
  RewardsList? list;

  /// Whether [list] is the server's answer of this visit. Saved rewards are
  /// for reading only.
  bool isFresh = false;
  bool isLoading = false;

  /// The server couldn't be reached: [list] is from an earlier visit.
  bool get isOffline => list != null && !isFresh && !isLoading;

  bool get isMember => _auth.isAuthenticated;

  /// The member's points: the ones the rewards were judged by, or else what
  /// the rest of the app shows. Never a saved balance. Null while unknown.
  int? get balance =>
      !isMember ? null : (isFresh ? list?.balance : null) ?? _points.balance;

  // ---------------------------------------------------------------- Loading

  /// Asks the server again, keeping the current rewards meanwhile.
  Future<void> load() async {
    _opened = true;
    if (_auth.status == AuthStatus.unknown) return;
    final run = ++_run;
    isLoading = true;
    if (list == null) status = RewardsStatus.loading;
    _notify();

    var answered = false;
    await for (final Result<PassportFeed<RewardsList>> result
        in _repository.watchRewards(member: isMember)) {
      if (_disposed || run != _run) return;
      switch (result) {
        case Ok(:final value):
          // Saved rewards never replace the ones already showing.
          if (!value.isSaved || list == null) {
            list = value.value;
            status = RewardsStatus.ready;
          }
          if (!value.isSaved) answered = true;
        case Error():
          if (list == null) status = RewardsStatus.failed;
      }
      if (answered) isFresh = true;
      _notify();
    }
    if (_disposed || run != _run) return;
    isLoading = false;
    isFresh = answered;
    _notify();

    final known = list?.balance;
    if (answered && known != null && known != _points.balance) {
      unawaited(_points.refresh(known: known));
    }
  }

  /// The app came back, or the tab was shown again.
  void reloadIfOpened() {
    if (_opened) unawaited(load());
  }

  void _onPointsChanged() {
    if (_disposed) return;
    final now = _points.balance;
    if (_opened &&
        isMember &&
        !isLoading &&
        !isRedeeming &&
        now != null &&
        now != list?.balance) {
      unawaited(load());
    }
    _notify();
  }

  void _onAuthChanged() {
    final next = _auth.status;
    if (next == _authStatus) return;
    _authStatus = next;
    _session++;
    _run++;
    list = null;
    status = RewardsStatus.loading;
    isFresh = false;
    isLoading = false;
    _redeeming = null;
    failure = null;
    unanswered = null;
    _requestIds.clear();
    _notify();
    if (_opened) unawaited(load());
  }

  // --------------------------------------------------------------- Redeeming

  /// The request id of each voucher's current attempt, by tier and item.
  /// Kept until the server gives a clear answer, so that a retry, even
  /// after closing the sheet, can never redeem twice.
  final Map<(int, int), String> _requestIds = {};

  /// The voucher being redeemed; the buttons are off meanwhile.
  (int, int)? _redeeming;
  bool get isRedeeming => _redeeming != null;

  RedeemFailure? failure;
  (int, int)? _failed;

  /// The voucher of the last attempt that never got an answer. It may have
  /// been reserved: say so before the member chooses another one.
  RewardItem? unanswered;

  /// The server's current version of [reward]; null when it is no longer
  /// offered.
  Reward? current(Reward reward) =>
      list?.rewards.where((r) => r.id == reward.id && !r.isTeaser).firstOrNull;

  void logTierOpen(Reward reward) =>
      _analytics?.logRewardTierOpen(rewardId: reward.id);

  void logItemView(Reward reward, RewardItem item) =>
      _analytics?.logRewardItemView(rewardId: reward.id, itemId: item.id);

  /// The member goes to look in My vouchers.
  void dismissUnanswered() {
    unanswered = null;
    _notify();
  }

  /// The confirm sheet of [item] opens. An attempt that never got an answer
  /// goes on where it was.
  void startRedeem(Reward reward, RewardItem item, {required int points}) {
    if (_failed != (reward.id, item.id) ||
        failure?.problem != RedeemProblem.noAnswer) {
      failure = null;
    }
    _analytics?.logRewardRedeemStart(
        rewardId: reward.id, itemId: item.id, points: points);
    _notify();
  }

  /// Redeems [item] of [reward]; the member has agreed to the T&C. Null
  /// when it gave no voucher: [failure] says why. Does nothing while
  /// another redeem is waiting.
  Future<RedeemResult?> redeem(Reward reward, RewardItem item) async {
    if (!isMember || isRedeeming) return null;
    final session = _session;
    final key = (reward.id, item.id);
    final requestId = _requestIds.putIfAbsent(key, uuidV4);
    _redeeming = key;
    failure = null;
    _notify();

    final result = await _repository.redeem(
        rewardId: reward.id, itemId: item.id, requestId: requestId);
    if (_disposed || session != _session) return null;
    _redeeming = null;

    switch (result) {
      case Ok(:final value):
        _requestIds.remove(key);
        if (unanswered?.id == item.id) unanswered = null;
        _analytics?.logRewardRedeemed(
          rewardId: reward.id,
          itemId: item.id,
          points: value.pointsSpent,
        );
        final balance = value.balance;
        if (balance != null) list = list?.withBalance(balance);
        _notify();
        unawaited(_points.refresh(known: balance));
        unawaited(load());
        // So that the claim code can be shown at the office offline.
        unawaited(_repository.watchVouchers().drain<void>());
        return value;
      case Error(:final error):
        _fail(reward, item, error);
        return null;
    }
  }

  void _fail(Reward reward, RewardItem item, Exception error) {
    final (value, reason) = _explain(error);
    final key = (reward.id, item.id);
    failure = value;
    _failed = key;
    if (value.problem == RedeemProblem.noAnswer) {
      unanswered = item;
    } else {
      _requestIds.remove(key);
      if (unanswered?.id == item.id) unanswered = null;
    }
    _analytics?.logRewardRedeemFailed(
        rewardId: reward.id, itemId: item.id, reason: reason);
    final balance = error is RedeemRejected ? error.balance : null;
    if (balance != null) list = list?.withBalance(balance);
    _notify();
    unawaited(_points.refresh(known: balance));
    if (!value.canRetry) unawaited(load());
  }

  static (RedeemFailure, String) _explain(Exception error) {
    if (error is RedeemRejected) {
      final problem = switch (error.reason) {
        'not_enough_points' => RedeemProblem.notEnoughPoints,
        'terms_not_agreed' => RedeemProblem.termsNotAgreed,
        // `sold_out`, or a longer name for the one voucher.
        final r when r.endsWith('sold_out') => RedeemProblem.soldOut,
        final r when r == 'closed' || r.endsWith('not_found') =>
          RedeemProblem.unavailable,
        _ when error.isUnavailable => RedeemProblem.noAnswer,
        _ => RedeemProblem.other,
      };
      return (
        RedeemFailure(problem,
            message: error.message, pointsNeeded: error.pointsNeeded),
        error.reason,
      );
    }
    // Lost connections, server errors and unreadable answers: the server
    // may have reserved the voucher before the answer was lost.
    final offline = error is ApiException && error.isConnectivityProblem;
    return (
      const RedeemFailure(RedeemProblem.noAnswer),
      offline ? 'offline' : 'error'
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    _points.removeListener(_onPointsChanged);
    super.dispose();
  }
}
