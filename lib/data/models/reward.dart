import 'package:kltheguide/core/json.dart';

/// What a partner gives: one the member can choose, or the one of a claim.
class RewardVoucher {
  const RewardVoucher({
    required this.partnerName,
    required this.title,
    this.partnerLogo,
    this.category,
    this.value,
    this.howToUse,
    this.partnerValidUntil,
  });

  final String partnerName;
  final String title;
  final String? partnerLogo;
  final String? category;
  final String? value;
  final String? howToUse;

  /// Last day the voucher can be used at the PARTNER (a city date).
  final DateTime? partnerValidUntil;

  /// Claims say `title` and `value`; the vouchers of a tier may say
  /// `voucher_title` and `voucher_value`, like the table they come from.
  factory RewardVoucher.fromJson(JsonMap json) => RewardVoucher(
        partnerName: jsonString(json, 'partner_name').trim(),
        title: _text(json['voucher_title']) ?? _text(json['title']) ?? '',
        partnerLogo: _webUri(json['partner_logo'])?.toString(),
        category: _text(json['category']),
        value: _text(json['voucher_value']) ?? _text(json['value']),
        howToUse: _text(json['how_to_use']),
        partnerValidUntil: _date(json['partner_valid_until']),
      );
}

/// A voucher inside a tier, which the member can choose.
class RewardItem {
  const RewardItem({required this.id, required this.voucher, this.left});

  final int id;
  final RewardVoucher voucher;

  /// How many there are; null when the server doesn't say.
  final int? left;

  /// Throws [FormatException] without an id or a title: a voucher that
  /// can't be named must not be offered.
  factory RewardItem.fromJson(JsonMap json) {
    final voucher = RewardVoucher.fromJson(json);
    if (voucher.title.isEmpty) {
      throw const FormatException('Voucher without a title');
    }
    return RewardItem(
      id: _asInt(json['id']) ?? _int(json, 'item_id'),
      voucher: voucher,
      left: _asInt(json['quantity_left']),
    );
  }
}

/// The answer of `appRewardItems`.
class RewardItems {
  const RewardItems({required this.items, this.message, this.pointsCost});

  final List<RewardItem> items;

  /// The server's own words, for when there are none.
  final String? message;

  /// The tier's current cost, when the server repeats it here.
  final int? pointsCost;

  factory RewardItems.fromJson(JsonMap json) {
    final items = json['items'] ?? json['vouchers'];
    if (items is! List) {
      throw const FormatException('Reward items had an unexpected shape');
    }
    return RewardItems(
      items: jsonObjectList(items).map(RewardItem.fromJson).toList(),
      message: _text(json['message']),
      pointsCost: _asInt(json['points_cost']),
    );
  }
}

/// One reward tier of the Rewards tab (`appRewards` / `appRewardsPublic`):
/// live, or a teaser of which nothing is known yet.
class Reward {
  const Reward({
    required this.id,
    required this.isTeaser,
    this.title,
    this.pointsCost = 0,
    this.valueLabel,
    this.terms,
    this.isAvailable = false,
    this.hasItems = false,
    this.pointsNeeded,
  });

  final int id;

  /// Only announced: no cost, value or button.
  final bool isTeaser;
  final String? title;
  final int pointsCost;

  /// What its vouchers are worth ("RM100"); null when the server sends none.
  final String? valueLabel;

  /// This tier's own T&C; null when it has none.
  final String? terms;

  /// False when every voucher has been claimed.
  final bool isAvailable;

  /// Whether the office has put vouchers in it yet.
  final bool hasItems;

  /// Points the member still needs (0 = enough). Null for guests.
  final int? pointsNeeded;

  /// Null for a status this version doesn't know.
  static Reward? fromJson(JsonMap json) {
    final id = _int(json, 'id');
    return switch (jsonString(json, 'status')) {
      'teaser' => Reward(id: id, isTeaser: true),
      'live' => Reward(
          id: id,
          isTeaser: false,
          title: _text(json['title']),
          pointsCost: _int(json, 'points_cost'),
          valueLabel: _text(json['value_label']),
          terms: _text(json['terms']),
          isAvailable: jsonBool(json['available']),
          hasItems: jsonBool(json['has_items']),
          pointsNeeded: _asInt(json['points_needed']),
        ),
      _ => null,
    };
  }

  /// The same tier for a member with [balance] points, by the server's own
  /// rule. For the moment between redeeming and the next list.
  Reward withBalance(int balance) => isTeaser
      ? this
      : Reward(
          id: id,
          isTeaser: false,
          title: title,
          pointsCost: pointsCost,
          valueLabel: valueLabel,
          terms: terms,
          isAvailable: isAvailable,
          hasItems: hasItems,
          pointsNeeded: balance >= pointsCost ? 0 : pointsCost - balance,
        );
}

/// The answer of `appRewards` / `appRewardsPublic`.
class RewardsList {
  const RewardsList({
    required this.rewards,
    required this.office,
    this.balance,
    this.terms,
  });

  final List<Reward> rewards;
  final RewardOffice office;

  /// The member's points; null for guests.
  final int? balance;

  /// The T&C of every reward; null when the server has none.
  final String? terms;

  /// Throws [FormatException] when the list, or the member's balance, is
  /// missing: a bad answer is an error, never "no rewards" or 0 points.
  factory RewardsList.fromJson(JsonMap json, {required bool member}) {
    if (json['rewards'] is! List) {
      throw const FormatException('Rewards had an unexpected shape');
    }
    return RewardsList(
      rewards: jsonObjectList(json['rewards'])
          .map(Reward.fromJson)
          .nonNulls
          .toList(),
      office: RewardOffice.fromJson(json['office']),
      balance: member ? _int(json, 'balance') : null,
      terms: _text(json['terms']),
    );
  }

  RewardsList withBalance(int balance) => RewardsList(
        rewards: [for (final r in rewards) r.withBalance(balance)],
        office: office,
        balance: balance,
        terms: terms,
      );
}

/// Where vouchers are collected. Everything comes from the server; null is
/// "not known", and then not shown.
class RewardOffice {
  const RewardOffice({
    this.name,
    this.address,
    this.phone,
    this.mapsUrl,
    this.weekdayHours,
    this.saturdayHours,
    this.sundayHours,
  });

  final String? name;
  final String? address;
  final String? phone;
  final Uri? mapsUrl;
  final String? weekdayHours;
  final String? saturdayHours;
  final String? sundayHours;

  bool get isEmpty => name == null && address == null && phone == null;

  factory RewardOffice.fromJson(Object? json) {
    if (json is! Map) return const RewardOffice();
    final hours = json['hours'];
    String? at(String day) => hours is Map ? _text(hours[day]) : null;
    return RewardOffice(
      name: _text(json['name']),
      address: _text(json['address']),
      phone: _text(json['phone']),
      mapsUrl: _webUri(json['maps_url']),
      weekdayHours: at('weekday'),
      saturdayHours: at('saturday'),
      sundayHours: at('sunday'),
    );
  }
}

enum ClaimStatus {
  /// Waiting at the office.
  reserved,
  collected,

  /// Not collected in time.
  expired,

  /// By the office; the points were given back.
  cancelled,

  /// A status this version doesn't know.
  unknown;

  static ClaimStatus parse(String value) => switch (value) {
        'reserved' => reserved,
        'collected' => collected,
        'expired' => expired,
        'cancelled' => cancelled,
        _ => unknown,
      };
}

/// A redeemed voucher (`appRedeemReward`'s claim, `appMyVouchers`).
class RewardClaim {
  const RewardClaim({
    required this.id,
    required this.code,
    required this.status,
    required this.voucher,
    this.collectBy,
    this.collectedAt,
  });

  final int id;

  /// Shown to staff at the office, e.g. `KLTG-7F3K-29QD`.
  final String code;
  final ClaimStatus status;

  final RewardVoucher voucher;

  /// Last day to collect it at our OFFICE (a city date).
  final DateTime? collectBy;

  /// In UTC.
  final DateTime? collectedAt;

  factory RewardClaim.fromJson(JsonMap json) {
    final code = jsonString(json, 'claim_code').trim();
    if (code.isEmpty) throw const FormatException('Claim without a code');
    return RewardClaim(
      id: _int(json, 'id'),
      code: code,
      status: ClaimStatus.parse(jsonString(json, 'status')),
      voucher: RewardVoucher.fromJson(jsonObject(json['voucher'], 'voucher')),
      collectBy: _date(json['collect_by']),
      collectedAt: DateTime.tryParse(jsonString(json, 'collected_at'))?.toUtc(),
    );
  }
}

/// The answer of a successful `appRedeemReward`.
class RedeemResult {
  const RedeemResult({
    required this.claim,
    required this.pointsSpent,
    required this.balance,
  });

  final RewardClaim claim;
  final int pointsSpent;

  /// The new balance; null if the server couldn't read it.
  final int? balance;

  factory RedeemResult.fromJson(JsonMap json) => RedeemResult(
        claim: RewardClaim.fromJson(jsonObject(json['claim'], 'claim')),
        pointsSpent: _int(json, 'points_spent'),
        balance: _asInt(json['balance']),
      );
}

/// The answer of `appMyVouchers`, newest first.
class MyVouchers {
  const MyVouchers({required this.claims, required this.office});

  final List<RewardClaim> claims;
  final RewardOffice office;

  factory MyVouchers.fromJson(JsonMap json) {
    if (json['vouchers'] is! List) {
      throw const FormatException('My vouchers had an unexpected shape');
    }
    return MyVouchers(
      claims:
          jsonObjectList(json['vouchers']).map(RewardClaim.fromJson).toList(),
      office: RewardOffice.fromJson(json['office']),
    );
  }
}

int? _asInt(Object? value) => switch (value) {
      num n => n.toInt(),
      String s => int.tryParse(s),
      _ => null,
    };

int _int(JsonMap json, String key) =>
    _asInt(json[key]) ??
    (throw FormatException('"$key" missing or not a number'));

String? _text(Object? value) {
  final text = value?.toString().replaceAll('\r\n', '\n').trim() ?? '';
  return text.isEmpty ? null : text;
}

Uri? _webUri(Object? value) {
  final uri = Uri.tryParse(_text(value) ?? '');
  if (uri == null || uri.host.isEmpty) return null;
  return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
}

/// `YYYY-MM-DD` as a plain date, whatever the phone's time zone.
DateTime? _date(Object? value) {
  final match =
      RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(_text(value) ?? '');
  if (match == null) return null;
  final [
    year,
    month,
    day
  ] = [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  return year == 0 ? null : DateTime(year, month, day);
}
