import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/data/repositories/reward_repository.dart';

enum ChooseVoucherStatus {
  loading,
  ready,

  /// The server won't show them: [ChooseVoucherViewModel.message] says why.
  refused,

  /// No usable answer.
  failed,
}

/// The vouchers inside one tier. Always the server's current ones, as they
/// can run out any moment.
class ChooseVoucherViewModel extends ChangeNotifier {
  ChooseVoucherViewModel(this._repository, {required this.rewardId});

  final RewardRepository _repository;
  final int rewardId;
  bool _disposed = false;
  int _run = 0;

  ChooseVoucherStatus status = ChooseVoucherStatus.loading;
  RewardItems? items;

  /// The server's own text, or empty.
  String message = '';

  /// Keeps the current vouchers while asking again, but not after a failure:
  /// they may be gone.
  Future<void> load() async {
    final run = ++_run;
    if (items == null) status = ChooseVoucherStatus.loading;
    _notify();
    final result = await _repository.fetchItems(rewardId: rewardId);
    if (_disposed || run != _run) return;
    switch (result) {
      case Ok(:final value):
        items = value;
        message = value.message ?? '';
        status = ChooseVoucherStatus.ready;
      case Error(:final error):
        items = null;
        final refused = error is RedeemRejected &&
            !error.isUnavailable &&
            error.message.isNotEmpty;
        message = refused ? error.message : '';
        status =
            refused ? ChooseVoucherStatus.refused : ChooseVoucherStatus.failed;
        debugPrint('ChooseVoucherViewModel: $error');
    }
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
