import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/data/repositories/reward_repository.dart';
import 'package:kltheguide/features/rewards/rewards_view_model.dart'
    show RewardsStatus;

/// My vouchers: the member's claims, saved ones first, then the server's.
class MyVouchersViewModel extends ChangeNotifier {
  MyVouchersViewModel(this._repository);

  final RewardRepository _repository;
  bool _disposed = false;
  int _run = 0;

  RewardsStatus status = RewardsStatus.loading;

  /// Set while [status] is ready, and kept during a reload.
  MyVouchers? vouchers;

  /// The server couldn't be reached: [vouchers] are from an earlier visit.
  bool isOffline = false;

  Future<void> load() async {
    final run = ++_run;
    if (vouchers == null) status = RewardsStatus.loading;
    _notify();
    var answered = false;
    await for (final result in _repository.watchVouchers()) {
      if (_disposed || run != _run) return;
      switch (result) {
        case Ok(:final value):
          if (!value.isSaved || vouchers == null) {
            vouchers = value.value;
            status = RewardsStatus.ready;
          }
          if (!value.isSaved) answered = true;
        case Error():
          if (vouchers == null) status = RewardsStatus.failed;
      }
      if (answered) isOffline = false;
      _notify();
    }
    if (_disposed || run != _run) return;
    isOffline = !answered && vouchers != null;
    _notify();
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
