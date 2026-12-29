import 'package:kltheguide/l10n/l10n.dart';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/points_entry.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/data/repositories/stamp_repository.dart'
    show PassportFeed;
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// The server refused to redeem: its [reason] key (`sold_out`,
/// `not_enough_points`, ...) and its own [message].
class RedeemRejected implements Exception {
  const RedeemRejected(
    this.reason,
    this.message, {
    this.pointsNeeded,
    this.balance,
  });

  final String reason;
  final String message;

  /// Set for `not_enough_points`.
  final int? pointsNeeded;
  final int? balance;

  /// The server's own failure rather than a decision. The voucher may have
  /// been reserved all the same.
  bool get isUnavailable => reason == 'unavailable';

  @override
  String toString() => 'RedeemRejected($reason)';
}

/// Rewards and redeemed vouchers (`appRewards`, `appRewardsPublic`,
/// `appRewardItems`, `appRedeemReward`, `appMyVouchers`). The lists can be
/// read offline; choosing and redeeming always need the server.
class RewardRepository {
  RewardRepository({required ApiClient apiClient, required ResponseCache cache})
      : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  /// How long the last lists can still be shown offline.
  static const maxAge = Duration(days: 30);

  /// Saved rewards at once, then the server's. With [member], they say what
  /// the member can redeem.
  Stream<Result<PassportFeed<RewardsList>>> watchRewards(
          {required bool member}) =>
      _watch(
        key: member ? 'rewards_member' : 'rewards_public',
        action: member ? 'appRewards' : 'appRewardsPublic',
        member: member,
        parse: (json) => RewardsList.fromJson(json, member: member),
      );

  /// The member's saved vouchers at once, then the server's.
  Stream<Result<PassportFeed<MyVouchers>>> watchVouchers() => _watch(
        key: 'my_vouchers',
        action: 'appMyVouchers',
        member: true,
        parse: MyVouchers.fromJson,
      );

  /// The newest page of the member's points history: the saved one at once,
  /// then the server's. Older pages come from `PointsRepository`. The
  /// balance of a saved page is old and must not be shown.
  Stream<Result<PassportFeed<PointsHistoryPage>>> watchPointsHistory() =>
      _watch(
        key: 'points_history',
        action: 'appPointsHistory',
        member: true,
        parse: (json) => PointsHistoryPage.fromJson(json, offset: 0),
      );

  /// The vouchers inside a tier, never saved: what is left changes all the
  /// time. Fails with [RedeemRejected] when the server won't show them.
  Future<Result<RewardItems>> fetchItems({required int rewardId}) async =>
      (await _send(
        {'appRewardItems': 'true', 'reward_id': '$rewardId'},
        member: true,
      ))
          .map(RewardItems.fromJson);

  /// Redeems voucher [itemId] of tier [rewardId]; the member has agreed to
  /// the T&C. Sending the same
  /// [requestId] again returns the same voucher and takes no more points, so
  /// a retry must keep it. Fails with [RedeemRejected] when the server says
  /// no.
  Future<Result<RedeemResult>> redeem({
    required int rewardId,
    required int itemId,
    required String requestId,
  }) async =>
      (await _send(
        {
          'appRedeemReward': 'true',
          'reward_id': '$rewardId',
          'item_id': '$itemId',
          'agreed_terms': '1',
          'request_id': requestId,
        },
        member: true,
        timeout: const Duration(seconds: 30),
      ))
          .map(RedeemResult.fromJson);

  Stream<Result<PassportFeed<T>>> _watch<T>({
    required String key,
    required String action,
    required bool member,
    required T Function(JsonMap json) parse,
  }) {
    // Saved balances and claim codes are only for the session that loaded
    // them.
    final owner = member ? _sessionId() : '';
    var fetched = false;
    return _cache
        .cacheFirst<T>(
          key: key,
          maxAge: maxAge,
          fetch: () async {
            final result = await _send({action: 'true'}, member: member);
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

  /// A one-way fingerprint of the session, never the token itself.
  String _sessionId() =>
      sha256.convert(utf8.encode(_api.authToken ?? '')).toString();

  /// POSTs and checks the `{"ok": ...}` envelope.
  Future<Result<JsonMap>> _send(
    Map<String, String> fields, {
    required bool member,
    Duration? timeout,
  }) async {
    if (member && !_api.hasAuthToken) {
      return Result.error(ApiException(
          ApiErrorKind.http, CurrentLanguage.l10n.errorSignInFirst,
          statusCode: 401));
    }
    final ApiResponse response;
    switch (await _api.postRaw(fields, sendToken: member, timeout: timeout)) {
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
      int? number(String key) => int.tryParse('${json?[key]}');
      return Result.error(RedeemRejected(
        reason,
        message,
        pointsNeeded: number('points_needed'),
        balance: number('balance'),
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
