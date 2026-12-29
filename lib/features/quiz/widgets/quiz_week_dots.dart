import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/daily_quiz.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// The week's 7 days (Mon–Sun): played days filled, today outlined.
class QuizWeekDots extends StatelessWidget {
  const QuizWeekDots({super.key, required this.week});

  final List<QuizWeekDay> week;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    final weekday =
        DateFormat.E(Localizations.localeOf(context).toLanguageTag());

    return Row(
      children: [
        for (final day in week)
          Expanded(
            child: Semantics(
              label: [
                weekday.format(day.date),
                if (day.isToday) s.eventsToday,
                if (day.played) s.quizDayPlayed,
              ].join(', '),
              excludeSemantics: true,
              child: Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: day.played
                          ? extra.accent
                          : c.surfaceContainerHighest,
                      border: day.isToday
                          ? Border.all(color: c.primary, width: 2)
                          : null,
                    ),
                    child: day.played
                        ? Icon(Icons.check, size: 16, color: extra.onAccent)
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      weekday.format(day.date),
                      style: text.labelMedium?.copyWith(
                        color: day.isToday ? c.primary : c.onSurfaceVariant,
                        fontWeight: day.isToday ? FontWeight.w800 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
