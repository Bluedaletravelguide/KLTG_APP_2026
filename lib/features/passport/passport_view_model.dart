import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/data/repositories/stamp_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/device_location_service.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

enum PassportStatus { loading, ready, failed }

/// The tabs inside the Passport. Rewards has its own `RewardsViewModel`.
enum PassportSection { stamps, badges, rewards }

/// A list from the server, as far as it is known.
class _Listing<T> {
  int run = 0;
  PassportStatus status = PassportStatus.loading;

  /// Set while [status] is ready, and kept during a reload.
  T? value;

  /// The server couldn't be reached: [value] is from an earlier visit.
  bool isSaved = false;

  bool get needsReload => isSaved || status == PassportStatus.failed;

  void clear() {
    run++;
    status = PassportStatus.loading;
    value = null;
    isSaved = false;
  }
}

/// What the "You're near" card shows.
enum NearbyStatus {
  /// Nothing to show yet.
  idle,

  /// Not asked yet: explain first, then the system prompt.
  needsPermission,

  /// Refused in this session, but can be asked again.
  denied,

  /// Refused for good: only the settings page can change it.
  deniedForever,

  /// The phone's location is switched off.
  serviceOff,
  locating,

  /// Allowed, but no position was found.
  noFix,

  /// [PassportViewModel.nearby] is set.
  ready,
}

/// The closest place still to collect. [distanceM] is measured by the app,
/// for display only: the server decides the stamp.
class NearbyPlace {
  const NearbyPlace(this.place, this.distanceM);

  final CheckInPlace place;
  final double distanceM;

  bool get isWithinReach => distanceM <= place.radiusM;
}

enum CheckInProblem {
  tooFar,
  inaccurate,

  /// Only the approximate location is allowed.
  approximateOnly,
  mock,
  rateLimited,
  notFound,

  /// Not a failure: the member had this stamp, or partner badge, already.
  alreadyStamped,
  alreadyEarned,

  /// The partner only takes QR check-ins.
  qrOnly,
  offline,
  denied,
  deniedForever,
  serviceOff,
  noFix,

  /// Anything else: show [CheckInFailure.message] if there is one.
  other,
}

/// Why the last check-in gave no stamp.
class CheckInFailure {
  const CheckInFailure(
    this.problem, {
    this.message = '',
    this.distanceM,
    this.radiusM,
  });

  final CheckInProblem problem;

  /// The server's own text, or empty.
  final String message;

  /// The server's distances, for [CheckInProblem.tooFar].
  final int? distanceM;
  final int? radiusM;
}

/// The Passport tab: the stamps, the partner badges, the nearest place and
/// check-in.
///
/// Follows [AuthViewModel] (guests get the public list and no location at
/// all) and the tab ([setActive], [onAppHidden]): the location is only read
/// while the tab is on screen, and a reading stops when the user leaves.
class PassportViewModel extends ChangeNotifier {
  PassportViewModel({
    required StampRepository repository,
    required DeviceLocationService location,
    required AuthViewModel auth,
    AnalyticsService? analytics,
    void Function(int? balance)? onPointsChanged,
    void Function(int collected)? onCollectedChanged,
  })  : _repository = repository,
        _location = location,
        _auth = auth,
        _analytics = analytics,
        _onPointsChanged = onPointsChanged,
        _onCollectedChanged = onCollectedChanged {
    _authStatus = _auth.status;
    _auth.addListener(_onAuthChanged);
  }

  final StampRepository _repository;
  final DeviceLocationService _location;
  final AuthViewModel _auth;
  final AnalyticsService? _analytics;

  /// Told the server's new balance after a check-in (null if not sent).
  final void Function(int? balance)? _onPointsChanged;

  /// Told every stamp count the server sends for the member.
  final void Function(int collected)? _onCollectedChanged;

  late AuthStatus _authStatus;
  bool _disposed = false;
  bool _active = false;

  /// The app is in the background.
  bool _hidden = false;

  /// Bumped when the session changes, to drop answers for the old one.
  int _session = 0;
  int _locateRun = 0;

  final _stamps = _Listing<StampPassport>();
  final _partners = _Listing<PartnerBadges>();

  PassportStatus get status => _stamps.status;
  StampPassport? get passport => _stamps.value;
  PassportStatus get partnerStatus => _partners.status;
  PartnerBadges? get partners => _partners.value;

  PassportSection section = PassportSection.stamps;

  /// Whether [section] shows places from an earlier visit.
  bool get isSaved => switch (section) {
        PassportSection.stamps => _stamps.isSaved,
        PassportSection.badges => _partners.isSaved,
        PassportSection.rewards => false, // Says so itself.
      };

  String? _category;

  /// The badge category to show; null for all.
  String? get category =>
      partners?.categories.contains(_category) ?? false ? _category : null;

  /// The partners of [category].
  List<PartnerPlace> get shownPartners => [
        for (final place in partners?.places ?? const <PartnerPlace>[])
          if (category == null || place.category == category) place,
      ];

  NearbyStatus nearbyStatus = NearbyStatus.idle;
  LocationFix? _fix;
  bool _locatePending = false;
  bool _asking = false;

  /// Whether the user has refused the system prompt in this session.
  bool _refused = false;

  /// The place being checked in to; the buttons are off meanwhile.
  int? checkingInId;
  CheckInFailure? failure;

  /// A new stamp or badge whose animation hasn't been shown yet.
  CheckInResult? celebration;

  /// Debug builds only: tell the server a mock position is real, to test
  /// with an emulator or a mock location app. Does nothing in release.
  bool debugBypassMock = false;

  bool get isMember => _auth.isAuthenticated;
  bool get isActive => _active;
  bool get isCheckingIn => checkingInId != null;

  /// The member's first name, or null while unknown.
  String? get memberName {
    final name = _auth.member?.firstName.trim() ?? '';
    return isMember && name.isNotEmpty ? name : null;
  }

  /// Whether the location may be read without asking first.
  bool get hasLocationAccess => switch (nearbyStatus) {
        NearbyStatus.locating ||
        NearbyStatus.noFix ||
        NearbyStatus.ready =>
          true,
        _ => false,
      };

  /// The place to offer: the closest one the member can check in to, or
  /// else simply the closest one left.
  NearbyPlace? get nearby {
    final fix = _fix;
    if (fix == null || !isMember) return null;
    NearbyPlace? best;
    for (final place in _placesLeft) {
      final candidate =
          NearbyPlace(place, fix.distanceTo(place.lat, place.lng));
      if (best == null ||
          (candidate.isWithinReach && !best.isWithinReach) ||
          (candidate.isWithinReach == best.isWithinReach &&
              candidate.distanceM < best.distanceM)) {
        best = candidate;
      }
    }
    return best;
  }

  /// The stamps and partner badges still to collect by location.
  Iterable<CheckInPlace> get _placesLeft => [
        ...?passport?.places,
        ...?partners?.places.where((partner) => !partner.isQrOnly),
      ].where((place) => !place.isCollected);

  bool get hasPlacesLeft => _placesLeft.isNotEmpty;

  /// How far [place] was at the last reading; null while unknown. For
  /// display only: the server decides.
  double? distanceTo(CheckInPlace place) =>
      _fix?.distanceTo(place.lat, place.lng);

  CheckInPlace? placeById(int id) =>
      passport?.placeById(id) ?? partners?.placeById(id);

  // -------------------------------------------------------------- Sections

  /// The user picked a tab.
  void selectSection(PassportSection value) {
    if (value == section) return;
    section = value;
    if (value == PassportSection.badges) _analytics?.logBadgesTabOpen();
    if (value == PassportSection.rewards) {
      _analytics?.logRewardsOpen(isMember: isMember);
    }
    _notify();
  }

  void selectCategory(String? value) {
    _category = value;
    _notify();
  }

  /// Opens the tab where [place] is, and drops a filter that hides it.
  void reveal(CheckInPlace place) {
    switch (place) {
      case StampPlace():
        section = PassportSection.stamps;
      case PartnerPlace():
        section = PassportSection.badges;
        if (place.category != category) _category = null;
    }
    _notify();
  }

  // ------------------------------------------------------- Tab and session

  /// The tab was shown or left.
  void setActive(bool active) {
    if (active == _active) return;
    _active = active;
    if (!active) {
      _stopLocating();
      _notify();
      return;
    }
    if (_auth.status != AuthStatus.unknown) _opened();
    _notify();
  }

  void _opened() {
    _analytics?.logPassportOpen(isMember: isMember);
    _locatePending = true;
    _locateIfPending();
    load();
  }

  /// Whether the tab is on screen, so the location may be read.
  bool get _canLocate => _active && !_hidden;

  void _stopLocating() {
    _locateRun++;
    _location.stop();
    if (nearbyStatus == NearbyStatus.locating) {
      nearbyStatus = NearbyStatus.idle;
    }
  }

  /// The app went to the background.
  void onAppHidden() {
    _hidden = true;
    _stopLocating();
    _notify();
  }

  /// The app came back from the background, maybe from the settings page.
  void onAppShown() {
    _hidden = false;
    if (!_active || _asking) return;
    if (nearbyStatus == NearbyStatus.deniedForever) {
      // Settings may now say "ask every time".
      nearbyStatus = NearbyStatus.denied;
    }
    if (!isCheckingIn) locate();
    if (_stamps.needsReload) unawaited(_loadStamps());
    if (_partners.needsReload) unawaited(_loadPartners());
  }

  void _onAuthChanged() {
    final next = _auth.status;
    if (next == _authStatus) {
      _notify(); // The name may have changed.
      return;
    }
    _authStatus = next;
    _session++;
    _locateRun++;
    _stamps.clear();
    _partners.clear();
    _category = null;
    nearbyStatus = NearbyStatus.idle;
    _fix = null;
    checkingInId = null;
    failure = null;
    celebration = null;
    _notify();
    if (_active && next != AuthStatus.unknown) _opened();
  }

  // ---------------------------------------------------------------- Places

  /// Asks the server again, keeping the current places meanwhile.
  Future<void> load() => Future.wait([_loadStamps(), _loadPartners()]);

  Future<void> _loadStamps() => _load(
        _stamps,
        () => _repository.watchPlaces(member: isMember),
        onFresh: _reportCollected,
      );

  Future<void> _loadPartners() => _load(
      _partners, () => _repository.watchPartners(member: isMember));

  Future<void> _load<T>(
    _Listing<T> list,
    Stream<Result<PassportFeed<T>>> Function() watch, {
    VoidCallback? onFresh,
  }) async {
    if (_auth.status == AuthStatus.unknown) return;
    final run = ++list.run;
    if (list.value == null) {
      list.status = PassportStatus.loading;
      _notify();
    }
    var fresh = false;
    await for (final result in watch()) {
      if (_disposed || run != list.run) return;
      switch (result) {
        case Ok(:final value):
          fresh = !value.isSaved;
          // Saved places never replace the ones already showing: they may
          // miss a stamp that was just collected.
          if (fresh || list.value == null) {
            list.value = value.value;
            list.status = PassportStatus.ready;
          }
        case Error():
          if (list.value == null) list.status = PassportStatus.failed;
      }
      if (fresh) list.isSaved = false;
      _notify();
      if (fresh) onFresh?.call();
      _locateIfPending();
    }
    if (_disposed || run != list.run) return;
    list.isSaved = !fresh && list.value != null;
    _notify();
  }

  void _reportCollected() {
    final collected = passport?.collected;
    if (collected != null) _onCollectedChanged?.call(collected);
  }

  /// Pull to refresh.
  Future<void> refresh() async {
    if (!isCheckingIn) unawaited(locate());
    await load();
  }

  // -------------------------------------------------------------- Location

  void _locateIfPending() {
    // Saved places may be complete while the server has a new one: keep
    // waiting then.
    if (!_locatePending || !hasPlacesLeft) return;
    _locatePending = false;
    locate();
  }

  /// Reads the position once and finds the nearest place. Only shows the
  /// system prompt with [ask], after the card has explained why.
  Future<void> locate({bool ask = false}) async {
    if (!_canLocate || !isMember || _asking) return;
    if (passport != null && !hasPlacesLeft) return;
    final run = ++_locateRun;
    final access = await _access(ask: ask);
    if (_disposed || run != _locateRun) return;
    if (access != LocationAccess.granted) {
      _showAccess(access);
      return;
    }
    nearbyStatus = NearbyStatus.locating;
    _notify();
    _location.stop(); // An older reading still waiting.
    final fix = await _location.current();
    if (_disposed || run != _locateRun) return;
    _fix = fix;
    nearbyStatus = fix == null ? NearbyStatus.noFix : NearbyStatus.ready;
    _notify();
  }

  Future<LocationAccess> _access({required bool ask}) async {
    if (ask) _asking = true;
    final access = await _location.access(request: ask);
    if (ask) {
      _asking = false;
      _refused = access == LocationAccess.denied ||
          access == LocationAccess.deniedForever;
    }
    return access;
  }

  void _showAccess(LocationAccess access) {
    _fix = null;
    nearbyStatus = switch (access) {
      LocationAccess.granted => nearbyStatus,
      LocationAccess.denied =>
        _refused ? NearbyStatus.denied : NearbyStatus.needsPermission,
      LocationAccess.deniedForever => NearbyStatus.deniedForever,
      LocationAccess.serviceOff => NearbyStatus.serviceOff,
    };
    _notify();
  }

  Future<void> openAppSettings() => _location.openAppSettings();
  Future<void> openLocationSettings() => _location.openLocationSettings();

  // -------------------------------------------------------------- Check in

  /// Asks the server for the stamp or badge of [place] at the current
  /// position. True only when the server gave a new one ([celebration] is set
  /// then); otherwise [failure] says why. Does nothing while another
  /// check-in is waiting.
  Future<bool> checkIn(CheckInPlace place) async {
    if (!isMember || isCheckingIn) return false;
    final session = _session;
    checkingInId = place.id;
    failure = null;
    _notify();

    void fail(CheckInFailure value, String reason) {
      checkingInId = null;
      failure = value;
      _analytics?.logCheckInAttempt(
          landmarkId: place.id, success: false, reason: reason);
      _notify();
    }

    bool dropped() => _disposed || session != _session;

    // The user left before there was a position: nothing was sent, and
    // there is nothing to show.
    void leave() {
      checkingInId = null;
      _analytics?.logCheckInAttempt(
          landmarkId: place.id, success: false, reason: 'left');
      _notify();
    }

    final access = await _access(ask: true);
    if (dropped()) return false;
    if (access != LocationAccess.granted) {
      _showAccess(access);
      final (problem, reason) = switch (access) {
        LocationAccess.serviceOff => (
            CheckInProblem.serviceOff,
            'location_off'
          ),
        LocationAccess.deniedForever => (
            CheckInProblem.deniedForever,
            'permission_denied_forever'
          ),
        _ => (CheckInProblem.denied, 'permission_denied'),
      };
      fail(CheckInFailure(problem), reason);
      return false;
    }

    // A new reading: the member may have walked since the last one. It
    // also answers any [locate] still waiting.
    if (!_canLocate) {
      leave();
      return false;
    }
    _locateRun++;
    _location.stop();
    final fix = await _location.current();
    if (dropped()) return false;
    if (fix == null && !_canLocate) {
      leave();
      return false;
    }
    _fix = fix ?? _fix;
    nearbyStatus = _fix == null ? NearbyStatus.noFix : NearbyStatus.ready;
    if (fix == null) {
      fail(const CheckInFailure(CheckInProblem.noFix), 'no_position');
      return false;
    }

    final result = await _repository.checkIn(
      place: place,
      fix: kDebugMode && debugBypassMock
          ? LocationFix(
              lat: fix.lat,
              lng: fix.lng,
              accuracyM: fix.accuracyM,
              isMock: false)
          : fix,
    );
    if (dropped()) return false;

    switch (result) {
      case Ok(:final value):
        checkingInId = null;
        if (value.isPartner) {
          _partners.value = partners?.withCheckIn(value);
        } else {
          _stamps.value = passport?.withCheckIn(value);
        }
        if (value.alreadyStamped) {
          failure = CheckInFailure(value.isPartner
              ? CheckInProblem.alreadyEarned
              : CheckInProblem.alreadyStamped);
        } else {
          celebration = value;
        }
        _logResult(value);
        _notify();
        _onPointsChanged?.call(value.balance);
        if (value.isPartner) {
          unawaited(_loadPartners());
        } else {
          if (value.collected != null) _reportCollected();
          unawaited(_loadStamps());
        }
        return !value.alreadyStamped;
      case Error(:final error):
        final (value, reason) = await _explain(error);
        if (dropped()) return false;
        fail(value, reason);
        return false;
    }
  }

  void _logResult(CheckInResult result) {
    final analytics = _analytics;
    if (analytics == null) return;
    analytics.logCheckInAttempt(
      landmarkId: result.placeId,
      success: !result.alreadyStamped,
      reason: result.alreadyStamped ? 'already_stamped' : 'ok',
    );
    if (result.alreadyStamped) return;
    if (result.isPartner) {
      analytics.logBadgeEarned(
          partnerId: result.placeId, points: result.stampPoints);
      return;
    }
    analytics.logStampCollected(
        landmarkId: result.placeId, points: result.stampPoints);
    if (result.completesPassport) {
      analytics.logPassportComplete(points: result.bonusPoints);
    }
  }

  /// The failure to show for [error], and its analytics reason.
  Future<(CheckInFailure, String)> _explain(Exception error) async {
    if (error is CheckInRejected) {
      final problem = switch (error.reason) {
        'too_far' when error.distanceM != null && error.radiusM != null =>
          CheckInProblem.tooFar,
        'inaccurate' => await _location.isApproximateOnly()
            ? CheckInProblem.approximateOnly
            : CheckInProblem.inaccurate,
        'mock' => CheckInProblem.mock,
        'rate_limited' => CheckInProblem.rateLimited,
        'not_found' => CheckInProblem.notFound,
        'qr_only' => CheckInProblem.qrOnly,
        _ => CheckInProblem.other,
      };
      return (
        CheckInFailure(problem,
            message: error.message,
            distanceM: error.distanceM,
            radiusM: error.radiusM),
        error.reason,
      );
    }
    if (error is ApiException && error.isConnectivityProblem) {
      return (const CheckInFailure(CheckInProblem.offline), 'offline');
    }
    return (const CheckInFailure(CheckInProblem.other), 'error');
  }

  void clearFailure() {
    if (failure == null) return;
    failure = null;
    _notify();
  }

  /// The animation of [celebration] was shown (or skipped).
  void endCelebration() {
    celebration = null;
    _notify();
  }

  void logDetailOpen(CheckInPlace place) {
    switch (place) {
      case StampPlace():
        _analytics?.logStampDetailOpen(
            landmarkId: place.id, stamped: place.isStamped);
      case PartnerPlace():
        _analytics?.logPartnerDetailOpen(partnerId: place.id);
    }
  }

  void logReviewOpen(PartnerPlace place) =>
      _analytics?.logPartnerReviewOpen(partnerId: place.id);

  void setDebugBypassMock(bool value) {
    debugBypassMock = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _location.stop();
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
