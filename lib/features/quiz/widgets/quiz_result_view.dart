import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/daily_quiz.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/points_view_model.dart';
import 'package:kltheguide/features/quiz/quiz_play_view_model.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_celebration.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_week_dots.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// The result: first-try score, points earned and new balance, the week
/// with today filled and the next bonus. All numbers are the server's.
class QuizResultView extends StatelessWidget {
  const QuizResultView({super.key, required this.vm});

  final QuizPlayViewModel vm;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final result = vm.result!;
    final points = result.points;
    final balance = context.watch<PointsViewModel>().balance;

    final content = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.page, vertical: AppSpacing.lg),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minHeight: (box.maxHeight - 2 * AppSpacing.lg)
                  .clamp(0, double.infinity)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: c.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.emoji_events,
                      size: 42, color: c.onSecondaryContainer),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                header: true,
                child: Text(AppConfig.localWellDone,
                    textAlign: TextAlign.center,
                    style: text.displayMedium?.copyWith(color: c.onSurface)),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                s.quizFirstTry(result.score, result.totalQuestions),
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xl),
              HomeCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Figure(
                        label: s.quizPointsEarned,
                        value: s.quizPoints(points.base),
                        color: c.secondary,
                        note: points.hasBonus
                            ? s.quizDayBonus(result.challengeDay, points.bonus)
                            : null,
                      ),
                    ),
                    // Hidden while unknown, never a made-up 0.
                    if (balance != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _Figure(
                          label: s.quizPointsBalance,
                          value: s.quizBalanceValue(balance),
                          color: c.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              HomeCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _Week(
                  quiz: vm.completedQuiz,
                  loading: vm.weekLoading,
                  onRetry: vm.reloadWeek,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!vm.completedNow || !points.hasBonus) return content;
    return Stack(children: [
      content,
      const Positioned.fill(child: QuizCelebration()),
    ]);
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.color,
    this.note,
  });

  final String label;
  final String value;
  final Color color;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: text.labelMedium?.copyWith(color: c.onSurfaceVariant)),
        Text(
          value,
          style: text.headlineMedium?.copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (note != null)
          Text(note!, style: text.labelLarge?.copyWith(color: c.secondary)),
      ],
    );
  }
}

/// This week's days and the next bonus.
class _Week extends StatelessWidget {
  const _Week({
    required this.quiz,
    required this.loading,
    required this.onRetry,
  });

  /// Null while loading or when it couldn't be loaded.
  final DailyQuiz? quiz;
  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final q = quiz;
    final bonus = q?.nextBonus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.quizThisWeek,
            style: text.titleMedium?.copyWith(color: c.onSurface)),
        const SizedBox(height: AppSpacing.md),
        if (q != null) ...[
          QuizWeekDots(week: q.week),
          if (bonus != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              s.quizNextBonus(q.daysToNextBonus!, bonus.points, bonus.day),
              style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            ),
          ],
        ] else if (loading)
          const Center(child: CircularProgressIndicator())
        else ...[
          Text(s.quizWeekFailed,
              style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: onRetry, child: Text(s.exploreRetry)),
          ),
        ],
      ],
    );
  }
}
