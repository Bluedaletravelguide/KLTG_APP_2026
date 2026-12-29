import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/repositories/bookmark_repository.dart';

/// The profile page's own state: the saved-items count. Who is signed in
/// comes from the app-wide `AuthViewModel`.
///
/// Points and stamps come from the app-wide `PointsViewModel` and
/// `StampCountViewModel`.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required BookmarkRepository bookmarks})
      : _bookmarks = bookmarks;

  final BookmarkRepository _bookmarks;
  bool _disposed = false;

  int? _savedCount;

  /// Bookmarks on the Saved page (places and blog posts); null until
  /// counted.
  int? get savedCount => _savedCount;

  Future<void> load() => refreshSavedCount();

  /// Recounts after coming back from the Saved page.
  Future<void> refreshSavedCount() async {
    _savedCount = await _bookmarks.count();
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
