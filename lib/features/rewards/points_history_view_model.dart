import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/points_entry.dart';
import 'package:kltheguide/data/repositories/points_repository.dart';
import 'package:kltheguide/data/repositories/reward_repository.dart';

/// The member's points history: the saved newest page first, then the
/// server's, and older pages on request.
class PointsHistoryViewModel extends ChangeNotifier {
  PointsHistoryViewModel({
    required RewardRepository rewards,
    required PointsRepository points,
  })  : _rewards = rewards,
        _points = points;

  final RewardRepository _rewards;
  final PointsRepository _points;
  bool _disposed = false;
  int _run = 0;
  int _nextOffset = 0;

  /// Null until the first page is here.
  List<PointsEntry>? entries;

  /// The server's current answer; never a saved balance.
  int? balance;

  /// Never set for saved entries: older ones need the server.
  bool hasMore = false;
  bool isLoading = false;

  /// The page asked for couldn't be loaded, and nothing saved replaces it.
  bool hasFailed = false;

  /// The server couldn't be reached: [entries] are from an earlier load.
  bool isOffline = false;

  /// Starts again from the newest entry.
  Future<void> load() async {
    final run = ++_run;
    isLoading = true;
    hasFailed = false;
    _notify();
    var answered = false;
    await for (final result in _rewards.watchPointsHistory()) {
      if (_disposed || run != _run) return;
      switch (result) {
        case Ok(:final value) when value.isSaved:
          entries ??= value.value.items;
        case Ok(:final value):
          answered = true;
          entries = value.value.items;
          _setPage(value.value);
        case Error():
          hasFailed = entries == null;
      }
      _notify();
    }
    if (_disposed || run != _run) return;
    isLoading = false;
    isOffline = !answered && entries != null;
    if (!answered) {
      balance = null;
      hasMore = false;
    }
    _notify();
  }

  Future<void> loadMore() async {
    if (!hasMore || isLoading) return;
    final run = ++_run;
    isLoading = true;
    hasFailed = false;
    _notify();
    final result = await _points.getHistory(offset: _nextOffset);
    if (_disposed || run != _run) return;
    isLoading = false;
    switch (result) {
      case Ok(:final value):
        entries = [...?entries, ...value.items];
        _setPage(value);
      case Error():
        hasFailed = true;
    }
    _notify();
  }

  /// What failed, again.
  Future<void> retry() => entries == null ? load() : loadMore();

  void _setPage(PointsHistoryPage page) {
    balance = page.balance;
    hasMore = page.hasMore && page.items.isNotEmpty;
    _nextOffset = page.nextOffset;
    isOffline = false;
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
