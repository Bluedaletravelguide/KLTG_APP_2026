import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/daily_quiz.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/quiz/daily_quiz_view_model.dart';
import 'package:kltheguide/features/quiz/quiz_page.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_week_dots.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// Home's "Daily KL Quiz" card for members: this week's days, today's
/// points and the button into the quiz. Nothing at all (not even the gap
/// above it) when the server has no quiz today.
class HomeQuizCard extends StatelessWidget {
  const HomeQuizCard({super.key});

  Future<void> _play(BuildContext context) async {
    final vm = context.read<DailyQuizViewModel>();
    await QuizPage.open(context);
    await vm.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DailyQuizViewModel>();
    if (vm.status == DailyQuizStatus.notReady) return const SizedBox.shrink();

    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final quiz = vm.quiz;

    if (vm.status == DailyQuizStatus.failed) {
      return _QuizCard(children: [
        const SizedBox(height: AppSpacing.md),
        Text(s.quizLoadFailed,
            style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          onPressed: vm.retry,
          style: OutlinedButton.styleFrom(
            foregroundColor: c.primary,
            side: BorderSide(color: c.outlineVariant),
            minimumSize: const Size.fromHeight(AppSpacing.minTouch),
            shape: const StadiumBorder(),
            textStyle: text.labelLarge,
          ),
          child: Text(s.exploreRetry),
        ),
      ]);
    }
    if (quiz == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.section, AppSpacing.page, 0),
        child: HomeSkeleton(height: 200),
      );
    }

    final points = quiz.result?.points ?? quiz.todayPoints;
    return _QuizCard(points: points, children: [
      if (points.hasBonus) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(s.quizDayBonus(quiz.challengeDay, points.bonus),
            style: text.labelMedium?.copyWith(color: c.secondary)),
      ],
      const SizedBox(height: AppSpacing.lg),
      QuizWeekDots(week: quiz.week),
      const SizedBox(height: AppSpacing.lg),
      if (quiz.isCompleted) ...[
        _QuizButton(label: s.quizDone, onPressed: null),
        const SizedBox(height: AppSpacing.sm),
        Text(
          quiz.week.isNotEmpty && quiz.week.last.isToday
              ? s.quizNewWeekTomorrow
              : s.quizTomorrow,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
        ),
      ] else
        _QuizButton(
          label: quiz.isStarted ? s.quizContinue : s.quizPlay,
          onPressed: () => _play(context),
        ),
    ]);
  }
}

/// The quiz teaser on the guest Home. Makes no request.
class GuestQuizCard extends StatelessWidget {
  const GuestQuizCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return _QuizCard(children: [
      const SizedBox(height: AppSpacing.sm),
      Text(
        s.quizGuestTeaser(AppConfig.cityShort),
        style: AppTextStyles.textTheme.bodyMedium
            ?.copyWith(color: context.tokenColors.onSurfaceVariant),
      ),
      const SizedBox(height: AppSpacing.md),
      _QuizButton(label: s.authSignIn, onPressed: () => showSignIn(context)),
    ]);
  }
}

/// The card with its title row, and the section gap above it.
class _QuizCard extends StatelessWidget {
  const _QuizCard({this.points, required this.children});

  final QuizPoints? points;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.section, AppSpacing.page, 0),
      child: HomeCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.quiz_outlined, size: 22, color: c.secondary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(s.guestDailyQuiz(AppConfig.cityShort),
                      style: AppTextStyles.textTheme.titleMedium
                          ?.copyWith(color: c.onSurface)),
                ),
                if (points != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: HomeChip(
                      label: s.quizPoints(points!.total),
                      background: extra.accent,
                      foreground: extra.onAccent,
                      mono: true,
                    ),
                  ),
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _QuizButton extends StatelessWidget {
  const _QuizButton({required this.label, required this.onPressed});

  final String label;

  /// Null: shown as done, not tappable.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final extra = context.tokenExtraColors;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: BrandConfig.navy,
        foregroundColor: BrandConfig.onNavy,
        disabledBackgroundColor: extra.successContainer,
        disabledForegroundColor: extra.onSuccessContainer,
        minimumSize: const Size.fromHeight(AppSpacing.minTouch),
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.textTheme.labelLarge,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
