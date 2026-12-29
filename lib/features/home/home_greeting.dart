import 'package:kltheguide/l10n/l10n.dart';

/// Part of the day, for Home's greeting.
enum DayPeriod {
  /// 05:00–11:59
  morning,

  /// 12:00–17:59
  afternoon,

  /// 18:00–04:59
  evening;

  /// [time] is the city's time (`BrandConfig.cityNow()`).
  static DayPeriod of(DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 12) return morning;
    if (h >= 12 && h < 18) return afternoon;
    return evening;
  }
}

/// "Good morning, Aisyah" in the app language; guests get a generic name
/// ("Good morning, traveller").
String homeGreeting(AppLocalizations s, DayPeriod period, {String? firstName}) {
  final greeting = switch (period) {
    DayPeriod.morning => s.greetingMorning,
    DayPeriod.afternoon => s.greetingAfternoon,
    DayPeriod.evening => s.greetingEvening,
  };
  final name = firstName?.trim() ?? '';
  return s.greetingWithName(
      greeting, name.isEmpty ? s.greetingGuestName : name);
}
