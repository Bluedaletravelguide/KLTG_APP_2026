import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/repositories/stamp_repository.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

/// How many stamps the member has, for Home's passport card and Profile.
/// Same source and cache as the Passport tab ([StampRepository]), which
/// hands every newer count to [update].
///
/// Follows [AuthViewModel]: loaded on sign-in, dropped on sign-out.
class StampCountViewModel extends ChangeNotifier {
  StampCountViewModel({
    required StampRepository repository,
    required AuthViewModel auth,
  })  : _repository = repository,
        _auth = auth;

  final StampRepository _repository;
  final AuthViewModel _auth;

  bool _wasMember = false;
  bool _disposed = false;
  int _generation = 0;
  int? _collected;

  /// Null while unknown (not loaded, failed, guest): show nothing then,
  /// never a made-up 0.
  int? get collected => _collected;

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

  /// Asks the server again. A failure keeps the current count.
  Future<void> refresh() async {
    if (!_auth.isAuthenticated) return;
    final generation = ++_generation;
    await for (final result in _repository.watchPlaces(member: true)) {
      if (_disposed || generation != _generation) return;
      final feed = result.valueOrNull;
      // A saved count never replaces a newer one.
      if (feed == null || (feed.isSaved && _collected != null)) continue;
      _set(feed.value.collected);
    }
  }

  /// Takes a count the Passport tab just got from the server.
  void update(int collected) {
    if (!_auth.isAuthenticated) return;
    _generation++;
    _set(collected);
  }

  void _set(int? value) {
    if (_disposed || value == _collected) return;
    _collected = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
