import 'package:kltheguide/l10n/l10n.dart';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/stamp_place.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/device_location_service.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// The places, and whether they are saved content (the network has not
/// answered yet, or failed).
class PassportFeed<T> {
  const PassportFeed(this.value, {required this.isSaved});

  final T value;
  final bool isSaved;
}

/// The server refused a check-in: its [reason] key (`too_far`, `mock`, ...)
/// and its own [message].
class CheckInRejected implements Exception {
  const CheckInRejected(
    this.reason,
    this.message, {
    this.distanceM,
    this.radiusM,
  });

  final String reason;
  final String message;

  /// Set for `too_far`.
  final int? distanceM;
  final int? radiusM;

  @override
  String toString() => 'CheckInRejected($reason)';
}

/// The Passport's places, partners and check-ins (`appStampPlaces`,
/// `appPartnerBadges`, their `...Public` versions and `appCheckIn`).
class StampRepository {
  StampRepository({required ApiClient apiClient, required ResponseCache cache})
      : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  /// How long the last lists can still be shown offline.
  static const maxAge = Duration(days: 30);

  /// Saved places at once, then the server's. With [member], the places
  /// carry the member's stamps.
  Stream<Result<PassportFeed<StampPassport>>> watchPlaces(
          {required bool member}) =>
      _watch(
        key: 'stamp_places',
        action: 'appStampPlaces',
        member: member,
        parse: (json) => StampPassport.fromJson(json, member: member),
      );

  /// Saved partners at once, then the server's. With [member], they carry
  /// the member's badges.
  Stream<Result<PassportFeed<PartnerBadges>>> watchPartners(
          {required bool member}) =>
      _watch(
        key: 'partner_badges',
        action: 'appPartnerBadges',
        member: member,
        parse: (json) => PartnerBadges.fromJson(json, member: member),
      );

  Stream<Result<PassportFeed<T>>> _watch<T>({
    required String key,
    required String action,
    required bool member,
    required T Function(JsonMap json) parse,
  }) {
    // Saved stamps and badges are only for the session that loaded them.
    final owner = member ? _sessionId() : '';
    var fetched = false;
    return _cache
        .cacheFirst<T>(
          key: '${key}_${member ? 'member' : 'public'}',
          maxAge: maxAge,
          fetch: () async {
            final result = await _send(
                {member ? action : '${action}Public': 'true'},
                member: member);
            fetched = result is Ok;
            return result.map((json) => {'owner': owner, 'answer': json});
          },
          parse: (saved) {
            final entry = jsonObject(saved, key);
            if (entry['owner'] != owner) {
              throw const FormatException('Saved for another session');
            }
            return parse(jsonObject(entry['answer'], key));
          },
        )
        .map((result) =>
            result.map((value) => PassportFeed(value, isSaved: !fetched)));
  }

  /// Asks the server for the stamp or badge of [place] at [fix]. Fails with
  /// [CheckInRejected] when the server says no. Safe to send again after a
  /// network failure: a stamp is never given twice.
  Future<Result<CheckInResult>> checkIn({
    required CheckInPlace place,
    required LocationFix fix,
  }) async =>
      (await _send({
        'appCheckIn': 'true',
        'landmark_id': '${place.id}',
        'lat': '${fix.lat}',
        'lng': '${fix.lng}',
        'accuracy_m': '${fix.accuracyM}',
        'is_mock': fix.isMock ? '1' : '0',
      }, member: true))
          .map((json) =>
              CheckInResult.fromJson(json, isPartner: place is PartnerPlace));

  /// A one-way fingerprint of the session, never the token itself.
  String _sessionId() =>
      sha256.convert(utf8.encode(_api.authToken ?? '')).toString();

  /// POSTs and checks the `{"ok": ...}` envelope.
  Future<Result<JsonMap>> _send(
    Map<String, String> fields, {
    required bool member,
  }) async {
    if (member && !_api.hasAuthToken) {
      return Result.error(ApiException(
          ApiErrorKind.http, CurrentLanguage.l10n.errorSignInFirst,
          statusCode: 401));
    }
    final ApiResponse response;
    switch (await _api.postRaw(fields, sendToken: member)) {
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
    final message = json?['error']?.toString() ?? '';
    final reason = json?['reason']?.toString() ?? '';
    if (reason.isNotEmpty) {
      return Result.error(CheckInRejected(
        reason,
        message,
        distanceM: (json?['distance_m'] as Object?).asInt,
        radiusM: (json?['radius_m'] as Object?).asInt,
      ));
    }
    return Result.error(ApiException(
      response.isSuccess ? ApiErrorKind.server : ApiErrorKind.http,
      message.isNotEmpty
          ? message
          : CurrentLanguage.l10n.errorServer(response.statusCode),
      statusCode: response.statusCode,
    ));
  }
}

extension on Object? {
  int? get asInt => switch (this) {
        num n => n.toInt(),
        String s => int.tryParse(s),
        _ => null,
      };
}
