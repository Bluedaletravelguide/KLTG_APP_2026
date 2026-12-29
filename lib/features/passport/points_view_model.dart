import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/repositories/points_repository.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

/// The member's points balance (`appPointsBalance`), shared by every place
/// that shows it: Profile, Home's passport card and the quiz result.
///
/// Follows [AuthViewModel]: loaded on sign-in, dropped on sign-out.
class PointsViewModel extends ChangeNotifier {
  PointsViewModel({
    required PointsRepository repository,
    required AuthViewModel auth,
  })  : _repository = repository,
        _auth = auth;

  final PointsRepository _repository;
  final AuthViewModel _auth;

  bool _wasMember = false;
  bool _disposed = false;
  int _generation = 0;
  int? _balance;

  /// Null while unknown (not loaded, failed, guest): show nothing then,
  /// never a made-up 0.
  int? get balance => _balance;

  void init() {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  void _onAuthChanged() {
    final member = _auth.isAuthenticated;
    if (member == _wasMember) return;
    _wasMember = member;
    _generation++;
    _set(null);
    if (member) refresh();
  }

  /// Reads the balance again. [known] is a balance the server has just
  /// sent with another answer: shown at once, and kept if this fails.
  Future<void> refresh({int? known}) async {
    if (!_auth.isAuthenticated) return;
    final generation = ++_generation;
    if (known != null) _set(known);
    final result = await _repository.getBalance();
    if (_disposed || generation != _generation) return;
    _set(result.valueOrNull ?? known);
  }

  void _set(int? value) {
    if (_disposed || value == _balance) return;
    _balance = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
