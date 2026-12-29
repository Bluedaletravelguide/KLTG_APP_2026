import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:kltheguide/services/consent_manager.dart';

/// How a member signed in or registered; the `method` parameter of the
/// standard `login` / `sign_up` events.
enum AuthMethod {
  email,
  google,
  apple;

  String get value => name;
}

/// The app's single entry point to Firebase Analytics. Registered once at
/// the root of the app (see `main.dart`); view models and widgets get it
/// with `context.read<AnalyticsService>()`.
///
/// Collection starts switched off (see the native
/// `firebase_analytics_collection_enabled` / `FIREBASE_ANALYTICS_COLLECTION_ENABLED`
/// flags) and is only switched on by [applyConsent] once UMP says the user
/// agreed. Every call swallows errors: analytics must never break a screen.
///
/// Names follow Firebase's limits: snake_case, at most 40 characters for
/// event and parameter names, 24 for user properties, 100 for values.
class AnalyticsService {
  AnalyticsService(this._analytics);

  final FirebaseAnalytics _analytics;

  /// For `MaterialApp.navigatorObservers`: logs a `screen_view` for every
  /// named route.
  late final FirebaseAnalyticsObserver observer = createObserver();

  /// A new observer for a nested [Navigator] (e.g. each bottom-nav tab): an
  /// observer can only be attached to one navigator.
  FirebaseAnalyticsObserver createObserver() =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  // Custom event names.
  static const eventQuizStart = 'quiz_start';
  static const eventQuizAnswer = 'quiz_answer';
  static const eventQuizComplete = 'quiz_complete';
  static const eventQuizBonus = 'quiz_bonus';
  static const eventPassportOpen = 'passport_open';
  static const eventStampDetailOpen = 'stamp_detail_open';
  static const eventCheckInAttempt = 'checkin_attempt';
  static const eventStampCollected = 'stamp_collected';
  static const eventPassportComplete = 'passport_complete';
  static const eventBadgesTabOpen = 'badges_tab_open';
  static const eventPartnerDetailOpen = 'partner_detail_open';
  static const eventPartnerReviewOpen = 'partner_review_open';
  static const eventBadgeEarned = 'badge_earned';
  static const eventRewardsOpen = 'rewards_open';
  static const eventRewardTierOpen = 'reward_tier_open';
  static const eventRewardItemView = 'reward_item_view';
  static const eventRewardRedeemStart = 'reward_redeem_start';
  static const eventRewardRedeemed = 'reward_redeemed';
  static const eventRewardRedeemFailed = 'reward_redeem_failed';
  static const eventMyVouchersOpen = 'my_vouchers_open';
  static const eventPointsHistoryOpen = 'points_history_open';
  static const eventOfficeMapsOpen = 'office_maps_open';
  static const eventOfficeCall = 'office_call';
  static const eventBannerImpression = 'banner_impression';
  static const eventBannerClick = 'banner_click';
  static const eventPlaceView = 'place_view';
  static const eventPlaceSave = 'place_save';
  static const eventAddToTrip = 'add_to_trip';
  static const eventEbookOpen = 'ebook_open';
  static const eventEbookPreviewLimit = 'ebook_preview_limit';
  static const eventEbookReaderSignIn = 'ebook_reader_sign_in';

  // Custom parameter and user property names.
  static const paramChallengeDay = 'challenge_day';
  static const paramQuestion = 'question';
  static const paramCorrect = 'correct';
  static const paramAttempt = 'attempt';
  static const paramPoints = 'points';
  static const paramScore = 'score';
  static const paramMember = 'member';
  static const paramLandmarkId = 'landmark_id';
  static const paramStamped = 'stamped';
  static const paramPartnerId = 'partner_id';
  static const paramRewardId = 'reward_id';
  static const paramItemId = 'item_id';
  static const paramResult = 'result';
  static const paramReason = 'reason';
  static const paramPlaceId = 'place_id';
  static const paramBannerName = 'banner_name';
  static const paramPlaceName = 'place_name';
  static const paramPlaceCategory = 'place_category';
  static const paramSaved = 'saved';
  static const paramTripDay = 'trip_day';
  static const paramAdded = 'added';
  static const paramEbookId = 'ebook_id';
  static const paramEbookTitle = 'ebook_title';
  static const paramEbookCategory = 'ebook_category';
  static const paramEbookAccess = 'access';
  static const paramEbookSource = 'source';
  static const paramFromCache = 'from_cache';
  static const paramPage = 'page';
  static const paramMethod = 'method';
  static const propertySignupSource = 'signup_source';

  // ------------------------------------------------------------- Consent

  /// Turns collection on or off and sets consent mode from UMP. Call after
  /// the UMP flow at launch and after the user changes their choice.
  Future<void> applyConsent([AnalyticsConsent? consent]) async {
    final c = consent ?? await ConsentManager.analyticsConsent();
    await _guard(() async {
      await _analytics.setConsent(
        analyticsStorageConsentGranted: c.analyticsStorage,
        adStorageConsentGranted: c.adStorage,
        adUserDataConsentGranted: c.adUserData,
        adPersonalizationSignalsConsentGranted: c.adPersonalization,
      );
      // No analytics consent: send nothing at all, not even the cookieless
      // pings consent mode would otherwise allow.
      await _analytics.setAnalyticsCollectionEnabled(c.analyticsStorage);
    });
  }

  // ---------------------------------------------------------------- Auth

  Future<void> logLogin(AuthMethod method) =>
      _guard(() => _analytics.logLogin(loginMethod: method.value));

  Future<void> logSignUp(AuthMethod method) =>
      _guard(() => _analytics.logSignUp(signUpMethod: method.value));

  /// The member's server id, so events from one member's devices are
  /// joined up. Never pass an email or other personal data. Null or empty
  /// clears it (logout).
  Future<void> setUserId(String? memberId) => _guard(() => _analytics.setUserId(
      id: (memberId == null || memberId.isEmpty) ? null : memberId));

  /// Clears the user id and member-specific user properties.
  Future<void> clearUser() async {
    await setUserId(null);
    await setSignupSource(null);
  }

  /// How the member's account was created, e.g. [AuthMethod.value].
  Future<void> setSignupSource(String? source) => _guard(() => _analytics
      .setUserProperty(name: propertySignupSource, value: _clip(source)));

  // ---------------------------------------------------------------- Quiz

  /// Today's quiz was opened with no question answered yet.
  Future<void> logQuizStart({required int challengeDay}) =>
      _log(eventQuizStart, {paramChallengeDay: challengeDay});

  /// One pick on [question] (1-based); [attempt] is 1 for the first try.
  Future<void> logQuizAnswer({
    required bool correct,
    required int attempt,
    required int question,
  }) =>
      _log(eventQuizAnswer, {
        paramCorrect: correct ? 1 : 0,
        paramAttempt: attempt,
        paramQuestion: question,
      });

  /// [score] is the questions right on the first try; [points] the total
  /// awarded, bonus included.
  Future<void> logQuizComplete({
    required int challengeDay,
    required int score,
    required int points,
  }) =>
      _log(eventQuizComplete, {
        paramChallengeDay: challengeDay,
        paramScore: score,
        paramPoints: points,
      });

  /// A bonus day (3 or 7) was completed; [points] is the bonus alone.
  Future<void> logQuizBonus({required int day, required int points}) =>
      _log(eventQuizBonus, {paramChallengeDay: day, paramPoints: points});

  // ------------------------------------------------------------ Passport
  // Never log where the member is, nor how far from a place.

  Future<void> logPassportOpen({required bool isMember}) =>
      _log(eventPassportOpen, {paramMember: isMember ? 1 : 0});

  Future<void> logStampDetailOpen({
    required int landmarkId,
    required bool stamped,
  }) =>
      _log(eventStampDetailOpen, {
        paramLandmarkId: landmarkId,
        paramStamped: stamped ? 1 : 0,
      });

  /// Every tap on "Check in" and how it ended: [reason] is `ok`, the
  /// server's reason (`too_far`, `mock`, ...) or the app's (`offline`,
  /// `permission_denied`, ...).
  Future<void> logCheckInAttempt({
    required int landmarkId,
    required bool success,
    required String reason,
  }) =>
      _log(eventCheckInAttempt, {
        paramLandmarkId: landmarkId,
        paramResult: success ? 'success' : 'failed',
        paramReason: reason,
      });

  /// A new stamp; [points] is the stamp's own, without the bonus.
  Future<void> logStampCollected({
    required int landmarkId,
    required int points,
  }) =>
      _log(eventStampCollected,
          {paramLandmarkId: landmarkId, paramPoints: points});

  /// The last stamp was collected; [points] is the bonus alone.
  Future<void> logPassportComplete({required int points}) =>
      _log(eventPassportComplete, {paramPoints: points});

  Future<void> logBadgesTabOpen() => _log(eventBadgesTabOpen, const {});

  Future<void> logPartnerDetailOpen({required int partnerId}) =>
      _log(eventPartnerDetailOpen, {paramPartnerId: partnerId});

  Future<void> logPartnerReviewOpen({required int partnerId}) =>
      _log(eventPartnerReviewOpen, {paramPartnerId: partnerId});

  /// A new partner badge.
  Future<void> logBadgeEarned({
    required int partnerId,
    required int points,
  }) =>
      _log(eventBadgeEarned, {paramPartnerId: partnerId, paramPoints: points});

  // ------------------------------------------------------------- Rewards
  // Never log a claim code.

  Future<void> logRewardsOpen({required bool isMember}) =>
      _log(eventRewardsOpen, {paramMember: isMember ? 1 : 0});

  /// The vouchers of a tier were opened, to choose one.
  Future<void> logRewardTierOpen({required int rewardId}) =>
      _log(eventRewardTierOpen, {paramRewardId: rewardId});

  /// The details of a voucher were opened.
  Future<void> logRewardItemView({
    required int rewardId,
    required int itemId,
  }) =>
      _log(eventRewardItemView,
          {paramRewardId: rewardId, paramItemId: itemId});

  /// The confirm sheet was opened.
  Future<void> logRewardRedeemStart({
    required int rewardId,
    required int itemId,
    required int points,
  }) =>
      _log(eventRewardRedeemStart, {
        paramRewardId: rewardId,
        paramItemId: itemId,
        paramPoints: points,
      });

  Future<void> logRewardRedeemed({
    required int rewardId,
    required int itemId,
    required int points,
  }) =>
      _log(eventRewardRedeemed, {
        paramRewardId: rewardId,
        paramItemId: itemId,
        paramPoints: points,
      });

  /// [reason] is the server's (`sold_out`, `not_enough_points`, ...) or the
  /// app's (`offline`, `error`).
  Future<void> logRewardRedeemFailed({
    required int rewardId,
    required int itemId,
    required String reason,
  }) =>
      _log(eventRewardRedeemFailed, {
        paramRewardId: rewardId,
        paramItemId: itemId,
        paramReason: reason,
      });

  Future<void> logMyVouchersOpen() => _log(eventMyVouchersOpen, const {});

  Future<void> logPointsHistoryOpen() => _log(eventPointsHistoryOpen, const {});

  Future<void> logOfficeMapsOpen() => _log(eventOfficeMapsOpen, const {});

  Future<void> logOfficeCall() => _log(eventOfficeCall, const {});

  // ------------------------------------------------------------- Screens

  /// A screen view the navigator observers can't see, e.g. switching back
  /// to a bottom-nav tab that was already open.
  Future<void> logScreenView(String screenName) =>
      _guard(() => _analytics.logScreenView(screenName: _clip(screenName)));

  // ------------------------------------------------------------- Banners

  Future<void> logBannerImpression(String bannerName) =>
      _log(eventBannerImpression, {paramBannerName: bannerName});

  Future<void> logBannerClick(String bannerName) =>
      _log(eventBannerClick, {paramBannerName: bannerName});

  // -------------------------------------------------------------- Places

  /// The place detail page was opened. [placeId] is `Place.id`
  /// (category and title): there is no server id.
  Future<void> logPlaceView({
    required String placeId,
    required String name,
    required String category,
  }) =>
      _log(eventPlaceView, _place(placeId, name, category));

  /// A place was saved ([saved] true) or removed from saved.
  Future<void> logPlaceSave({
    required String placeId,
    required String name,
    required String category,
    required bool saved,
  }) =>
      _log(eventPlaceSave,
          {..._place(placeId, name, category), paramSaved: saved ? 1 : 0});

  /// "Add to My Trip" on [day] ("Day 2"); [added] is false when the place
  /// was already in that day.
  Future<void> logAddToTrip({
    required String placeId,
    required String name,
    required String category,
    required String day,
    required bool added,
  }) =>
      _log(eventAddToTrip, {
        ..._place(placeId, name, category),
        paramTripDay: day,
        paramAdded: added ? 1 : 0,
      });

  // -------------------------------------------------------------- E-Books

  /// A book opened in the reader. [access] is `preview` or `full`;
  /// [source] is `api` (`appEbookFile`) or `url` (the old content link).
  Future<void> logEbookOpen({
    required String ebookId,
    required String title,
    required String category,
    required String access,
    required String source,
    required bool fromCache,
  }) =>
      _log(eventEbookOpen, {
        ..._ebook(ebookId, title, category),
        paramEbookAccess: access,
        paramEbookSource: source,
        paramFromCache: fromCache ? 1 : 0,
      });

  /// A guest reached the last preview page ([page]).
  Future<void> logEbookPreviewLimit({
    required String ebookId,
    required String title,
    required String category,
    required int page,
  }) =>
      _log(eventEbookPreviewLimit,
          {..._ebook(ebookId, title, category), paramPage: page});

  /// A guest signed in from the reader's "Keep reading" sheet.
  Future<void> logEbookReaderSignIn({
    required String ebookId,
    required String title,
    required String category,
  }) =>
      _log(eventEbookReaderSignIn, _ebook(ebookId, title, category));

  /// A print copy was added to the basket: Firebase's standard
  /// `add_to_cart`, in MYR at the lowest (Peninsular) price.
  Future<void> logAddToBasket({
    required String ebookId,
    required String title,
    required String category,
    required double price,
  }) =>
      _guard(() => _analytics.logAddToCart(
            currency: 'MYR',
            value: price,
            items: [
              AnalyticsEventItem(
                itemId: _clip(ebookId),
                itemName: _clip(title),
                itemCategory: _clip(category),
                price: price,
                quantity: 1,
              ),
            ],
          ));

  static Map<String, Object> _ebook(
          String ebookId, String title, String category) =>
      {
        paramEbookId: ebookId,
        paramEbookTitle: title,
        paramEbookCategory: category,
      };

  static Map<String, Object> _place(
          String placeId, String name, String category) =>
      {
        paramPlaceId: placeId,
        paramPlaceName: name,
        paramPlaceCategory: category,
      };

  // ------------------------------------------------------------- Helpers

  Future<void> _log(String name, Map<String, Object> parameters) => _guard(
        () => _analytics.logEvent(
          name: name,
          parameters: {
            for (final e in parameters.entries)
              e.key: e.value is String ? _clip(e.value as String)! : e.value,
          },
        ),
      );

  /// Firebase drops string values over 100 characters.
  static String? _clip(String? value) =>
      value == null || value.length <= 100 ? value : value.substring(0, 100);

  static Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } catch (e) {
      debugPrint('AnalyticsService: $e');
    }
  }
}
