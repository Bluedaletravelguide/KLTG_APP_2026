import 'package:intl/intl.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// Dates, numbers, money and distances in the app's language.
///
/// English keeps the day first ("22 Jan 2027"); every other language uses
/// its own usual order ("2027年1月22日"). Dates are shown as given: convert
/// a UTC moment to the city's clock first (`BrandConfig.cityUtcOffset`).
abstract final class AppFormats {
  static DateFormat _date(
    AppLocalizations l,
    String english,
    DateFormat Function(String locale) other,
  ) =>
      l.localeName == 'en' ? DateFormat(english, 'en') : other(l.localeName);

  /// "22 Jan 2027".
  static String date(AppLocalizations l, DateTime d) =>
      _date(l, 'd MMM y', DateFormat.yMMMd).format(d);

  /// "22 January 2027".
  static String longDate(AppLocalizations l, DateTime d) =>
      _date(l, 'd MMMM y', DateFormat.yMMMMd).format(d);

  /// "22 Jan".
  static String dayMonth(AppLocalizations l, DateTime d) =>
      _date(l, 'd MMM', DateFormat.MMMd).format(d);

  /// "Fri 22 Jan".
  static String weekdayDayMonth(AppLocalizations l, DateTime d) =>
      _date(l, 'EEE d MMM', DateFormat.MMMEd).format(d);

  /// "Friday, 22 January".
  static String longWeekdayDayMonth(AppLocalizations l, DateTime d) =>
      _date(l, 'EEEE, d MMMM', DateFormat.MMMMEEEEd).format(d);

  /// "Mon – Fri", for opening hours (1 = Monday, as in [DateTime.weekday]).
  static String weekdayRange(AppLocalizations l, int from, int to,
          {bool long = false}) =>
      '${weekday(l, from, long: long)} – ${weekday(l, to, long: long)}';

  /// "Sat", or "Saturday" when [long] (1 = Monday).
  static String weekday(AppLocalizations l, int weekday, {bool long = false}) {
    final format =
        long ? DateFormat.EEEE(l.localeName) : DateFormat.E(l.localeName);
    // 1 January 2024 was a Monday.
    return format.format(DateTime(2024, 1, weekday));
  }

  /// "RM 12.50"; with [cents] false, whole amounts drop the ".00".
  static String money(double value, {bool cents = true, String? locale}) {
    final whole = value == value.roundToDouble();
    final pattern = cents || !whole ? '#,##0.00' : '#,##0';
    return 'RM ${NumberFormat(pattern, locale ?? CurrentLanguage.code).format(value)}';
  }

  /// "850 m", or "1.2 km" from a kilometre up.
  static String distance(AppLocalizations l, num metres) =>
      metres.round() < 1000
          ? l.distanceMetres(metres.round())
          : l.distanceKilometres(
              NumberFormat('0.0', l.localeName).format(metres / 1000));
}
