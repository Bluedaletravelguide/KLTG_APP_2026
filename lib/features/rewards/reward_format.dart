import 'package:kltheguide/l10n/app_formats.dart';
import 'package:flutter/widgets.dart';

import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// The T&C from the server: the tier's own, then the [general] ones.
String rewardTerms(AppLocalizations s, Reward reward, String? general) {
  final texts = [reward.terms, general].nonNulls;
  return texts.isEmpty ? s.rewardsTermsMissing : texts.join('\n\n');
}

/// "22 Jan 2027", in the app's language. [date] is a plain city date.
String rewardDate(BuildContext context, DateTime date) =>
    AppFormats.date(context.l10n, date);

/// The same for a moment in time, on the city's clock.
String rewardMoment(BuildContext context, DateTime moment) =>
    rewardDate(context, moment.toUtc().add(BrandConfig.cityUtcOffset));
