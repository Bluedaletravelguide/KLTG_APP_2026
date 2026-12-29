import 'package:kltheguide/core/json.dart';

/// A place where a member can check in: a landmark ([StampPlace]) or a
/// partner ([PartnerPlace]). Ids are unique over both.
sealed class CheckInPlace {
  const CheckInPlace({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.lat,
    required this.lng,
    required this.radiusM,
  });

  final int id;
  final String name;
  final String description;

  /// Photo of the place; null when it has none.
  final String? image;
  final double lat;
  final double lng;

  /// How close a member must be to check in. The server decides.
  final int radiusM;

  /// Whether the member has this stamp or badge. Always false for guests.
  bool get isCollected;

  /// When the member checked in, in UTC (null if the server sent none).
  /// Show it on the city's clock, not the phone's.
  DateTime? get collectedAt;
}

/// One landmark of the Passport (`appStampPlaces` / `appStampPlacesPublic`).
class StampPlace extends CheckInPlace {
  const StampPlace({
    required super.id,
    required super.name,
    required super.description,
    required super.image,
    required this.stampImage,
    required this.stampColor,
    required super.lat,
    required super.lng,
    required super.radiusM,
    this.stampedAt,
    this.isStamped = false,
  });

  /// The stamp artwork (transparent, without a date); null when it has none.
  final String? stampImage;

  /// The stamp's ink as 0xAARRGGBB; null when the server sends none.
  final int? stampColor;
  final bool isStamped;
  final DateTime? stampedAt;

  @override
  bool get isCollected => isStamped;
  @override
  DateTime? get collectedAt => stampedAt;

  /// Throws [FormatException] when a number is missing, so a bad answer is
  /// an error, never a place in the wrong spot.
  factory StampPlace.fromJson(JsonMap json) => StampPlace(
        id: _int(json, 'id'),
        name: jsonString(json, 'name'),
        description: jsonString(json, 'short_description').trim(),
        image: _url(json['image']),
        stampImage: _url(json['stamp_image']),
        stampColor: _color(json['stamp_color']),
        lat: _double(json, 'lat'),
        lng: _double(json, 'lng'),
        radiusM: _int(json, 'radius_m'),
        isStamped: jsonBool(json['stamped']),
        stampedAt: DateTime.tryParse(jsonString(json, 'stamped_at'))?.toUtc(),
      );

  StampPlace stamped(DateTime? at) => StampPlace(
        id: id,
        name: name,
        description: description,
        image: image,
        stampImage: stampImage,
        stampColor: stampColor,
        lat: lat,
        lng: lng,
        radiusM: radiusM,
        isStamped: true,
        stampedAt: at,
      );
}

/// All places, with the member's progress.
class StampPassport {
  const StampPassport({
    required this.places,
    required this.collected,
    required this.total,
    required this.bonusPoints,
    required this.isBonusAwarded,
  });

  final List<StampPlace> places;

  /// Null for guests.
  final int? collected;
  final int total;

  /// Points for collecting every stamp; 0 when there is no such bonus.
  final int bonusPoints;
  final bool isBonusAwarded;

  bool get isComplete => total > 0 && (collected ?? 0) >= total;

  StampPlace? placeById(int id) {
    for (final place in places) {
      if (place.id == id) return place;
    }
    return null;
  }

  factory StampPassport.fromJson(JsonMap json, {required bool member}) {
    if (json['places'] is! List) {
      throw const FormatException('Stamp places had an unexpected shape');
    }
    final bonus = json['all_bonus'];
    return StampPassport(
      places: jsonObjectList(json['places']).map(StampPlace.fromJson).toList(),
      collected: member ? _int(json, 'collected') : null,
      total: _int(json, 'total'),
      bonusPoints: bonus is Map ? _tryInt(bonus['points']) ?? 0 : 0,
      isBonusAwarded: bonus is Map && jsonBool(bonus['awarded']),
    );
  }

  /// This passport with the stamp the server has just confirmed.
  StampPassport withCheckIn(CheckInResult result) => StampPassport(
        places: [
          for (final place in places)
            place.id == result.placeId ? place.stamped(result.stampedAt) : place,
        ],
        collected: result.collected ?? collected,
        total: result.total ?? total,
        bonusPoints: bonusPoints,
        isBonusAwarded: isBonusAwarded || result.bonusPoints > 0,
      );
}

/// One partner (`appPartnerBadges` / `appPartnerBadgesPublic`).
class PartnerPlace extends CheckInPlace {
  const PartnerPlace({
    required super.id,
    required super.name,
    required super.description,
    required super.image,
    required this.category,
    required this.address,
    required this.reviewUrl,
    required this.logo,
    required this.color,
    required super.lat,
    required super.lng,
    required super.radiusM,
    required this.isQrOnly,
    this.isCollected = false,
    this.collectedAt,
  });

  /// As the server names it; null when uncategorised.
  final String? category;
  final String? address;

  /// Our review on the website; null when there is none.
  final Uri? reviewUrl;

  /// The partner's logo; null when it has none.
  final String? logo;

  /// The badge's ring as 0xAARRGGBB; null when the server sends none.
  final int? color;

  /// The server refuses a check-in by location here.
  final bool isQrOnly;

  @override
  final bool isCollected;
  @override
  final DateTime? collectedAt;

  factory PartnerPlace.fromJson(JsonMap json) => PartnerPlace(
        id: _int(json, 'id'),
        name: jsonString(json, 'name'),
        description: jsonString(json, 'short_description').trim(),
        image: _url(json['image']),
        category: _text(json['category']),
        address: _text(json['address']),
        reviewUrl: _webUri(json['review_url']),
        logo: _url(json['badge_image']),
        color: _color(json['stamp_color']),
        lat: _double(json, 'lat'),
        lng: _double(json, 'lng'),
        radiusM: _int(json, 'radius_m'),
        isQrOnly: jsonString(json, 'checkin_method') == 'qr',
        isCollected: jsonBool(json['collected']),
        collectedAt:
            DateTime.tryParse(jsonString(json, 'collected_at'))?.toUtc(),
      );

  PartnerPlace collected(DateTime? at) => PartnerPlace(
        id: id,
        name: name,
        description: description,
        image: image,
        category: category,
        address: address,
        reviewUrl: reviewUrl,
        logo: logo,
        color: color,
        lat: lat,
        lng: lng,
        radiusM: radiusM,
        isQrOnly: isQrOnly,
        isCollected: true,
        collectedAt: at,
      );
}

/// All partners, with the member's progress.
class PartnerBadges {
  PartnerBadges({
    required this.places,
    required this.collected,
    required this.total,
  }) : categories = {
          for (final place in places)
            if (place.category != null) place.category!,
        }.toList();

  final List<PartnerPlace> places;

  /// Null for guests.
  final int? collected;
  final int total;

  /// The categories of [places], in the server's order.
  final List<String> categories;

  PartnerPlace? placeById(int id) {
    for (final place in places) {
      if (place.id == id) return place;
    }
    return null;
  }

  factory PartnerBadges.fromJson(JsonMap json, {required bool member}) {
    if (json['partners'] is! List) {
      throw const FormatException('Partners had an unexpected shape');
    }
    return PartnerBadges(
      places:
          jsonObjectList(json['partners']).map(PartnerPlace.fromJson).toList(),
      collected: member ? _int(json, 'collected') : null,
      total: _int(json, 'total'),
    );
  }

  /// These badges with the one the server has just confirmed.
  PartnerBadges withCheckIn(CheckInResult result) => PartnerBadges(
        places: [
          for (final place in places)
            place.id == result.placeId
                ? place.collected(result.stampedAt)
                : place,
        ],
        collected: result.collected ?? collected,
        total: result.total ?? total,
      );
}

/// A successful `appCheckIn`, at a landmark or a partner.
class CheckInResult {
  const CheckInResult({
    required this.placeId,
    required this.isPartner,
    required this.alreadyStamped,
    required this.stampedAt,
    required this.stampPoints,
    required this.bonusPoints,
    required this.totalPoints,
    required this.balance,
    required this.collected,
    required this.total,
  });

  final int placeId;

  /// A partner badge: [collected] and [total] count badges, not stamps.
  final bool isPartner;

  /// The member already had this stamp: nothing was awarded now.
  final bool alreadyStamped;
  final DateTime? stampedAt;

  final int stampPoints;

  /// The all-stamps bonus, when this check-in earned it; otherwise 0.
  final int bonusPoints;
  final int totalPoints;

  /// The new balance; null when the server couldn't read it.
  final int? balance;
  final int? collected;
  final int? total;

  /// Whether this check-in collected the last stamp.
  bool get completesPassport =>
      !isPartner &&
      !alreadyStamped &&
      collected != null &&
      total != null &&
      total! > 0 &&
      collected! >= total!;

  factory CheckInResult.fromJson(JsonMap json, {required bool isPartner}) {
    final stamp = jsonObject(json['stamp'], 'Check-in stamp');
    final points = jsonObject(json['points'], 'Check-in points');
    return CheckInResult(
      placeId: _int(stamp, 'landmark_id'),
      isPartner: isPartner,
      alreadyStamped: jsonBool(json['already_stamped']),
      stampedAt: DateTime.tryParse(jsonString(stamp, 'stamped_at'))?.toUtc(),
      stampPoints: _int(points, 'base'),
      bonusPoints: _int(points, 'bonus'),
      totalPoints: _int(points, 'total'),
      balance: _tryInt(json['balance']),
      collected: _tryInt(json['collected']),
      total: _tryInt(json['total']),
    );
  }
}

int? _tryInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value');

int _int(JsonMap json, String key) =>
    _tryInt(json[key]) ??
    (throw FormatException('"$key" missing or not a number'));

double _double(JsonMap json, String key) {
  final value = json[key];
  return (value is num ? value.toDouble() : double.tryParse('$value')) ??
      (throw FormatException('"$key" missing or not a number'));
}

String? _text(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}

String? _url(Object? value) => _text(value);

/// Only links a browser can open.
Uri? _webUri(Object? value) {
  final uri = Uri.tryParse(_text(value) ?? '');
  return uri != null &&
          uri.host.isNotEmpty &&
          (uri.isScheme('https') || uri.isScheme('http'))
      ? uri
      : null;
}

/// "#RRGGBB" as 0xFFRRGGBB, or null.
int? _color(Object? value) {
  final match = RegExp(r'^#([0-9A-Fa-f]{6})$').firstMatch('$value'.trim());
  return match == null ? null : 0xFF000000 | int.parse(match[1]!, radix: 16);
}
