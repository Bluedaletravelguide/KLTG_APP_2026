import 'package:kltheguide/core/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/repositories/quiz_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/passport/points_view_model.dart';
import 'package:kltheguide/features/quiz/daily_quiz_view_model.dart';
import 'package:kltheguide/features/quiz/quiz_play_view_model.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_question_view.dart';
import 'package:kltheguide/features/quiz/widgets/quiz_result_view.dart';
import 'package:kltheguide/l10n/l10n.dart';
import 'package:provider/provider.dart';

/// The daily quiz (design: docs/design/quiz/12_daily_kl_quiz.html): the
/// questions, then the result. Members only.
class QuizPage extends StatelessWidget {
  const QuizPage({super.key});

  static const routeName = '/quiz';

  /// Opens the quiz above the bottom bar; completes when it is closed.
  static Future<void> open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push(AppPageRoute<void>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => const QuizPage(),
      ));

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final daily = context.read<DailyQuizViewModel>();
        final points = context.read<PointsViewModel>();
        return QuizPlayViewModel(
          repository: context.read<QuizRepository>(),
          analytics: context.read<AnalyticsService?>(),
          onQuiz: daily.update,
          onCompleted: (balance) => points.refresh(known: balance),
        )..load();
      },
      child: const _QuizView(),
    );
  }
}

class _QuizView extends StatelessWidget {
  const _QuizView();

  /// [offline] without a connection, otherwise the server's own message.
  static String _message(AppLocalizations s, Exception error, String offline) =>
      switch (error) {
        ApiException(isConnectivityProblem: true) => offline,
        ApiException(:final message) => message,
        _ => s.quizLoadFailed,
      };

  Future<void> _pick(BuildContext context, String option) async {
    final s = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final error = await context.read<QuizPlayViewModel>().pick(option);
    if (error == null || !context.mounted) return;
    messenger.showSnackBar(SnackBar(
      // Huge text: the action goes below the message.
      actionOverflowThreshold: context.hasHugeText ? 0 : 0.25,
      behavior: SnackBarBehavior.floating,
      content: Text(_message(s, error, s.authOffline)),
      action: error is ApiException && error.statusCode == 409
          ? null // The quiz was reloaded instead.
          : SnackBarAction(
              label: s.exploreRetry,
              onPressed: () {
                if (context.mounted) _pick(context, option);
              },
            ),
    ));
  }

  Future<void> _confirmLeave(BuildContext context) async {
    final s = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.quizLeaveTitle),
        content: Text(s.quizLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.quizKeepPlaying),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.quizLeave),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuizPlayViewModel>();
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final quiz = vm.quiz;
    final error = vm.error;

    final body = switch (vm.status) {
      QuizPlayStatus.loading =>
        const Center(child: CircularProgressIndicator()),
      QuizPlayStatus.notReady =>
        _Message(icon: Icons.quiz_outlined, text: s.quizNotReady),
      QuizPlayStatus.failed => _Message(
          icon: Icons.cloud_off,
          text: error == null
              ? s.quizLoadFailed
              : _message(s, error, s.quizLoadFailed),
          onRetry: vm.load,
        ),
      QuizPlayStatus.playing => QuizQuestionView(
          key: ValueKey(vm.index),
          vm: vm,
          onPick: (option) => _pick(context, option),
        ),
      QuizPlayStatus.finished => QuizResultView(vm: vm),
    };

    final button = switch (vm.status) {
      QuizPlayStatus.playing when vm.isSolved => _BottomButton(
          label: vm.result != null ? s.quizSeeResult : s.quizNext,
          onPressed: vm.next,
        ),
      QuizPlayStatus.finished => _BottomButton(
          label: s.quizBackHome,
          onPressed: () => Navigator.of(context).pop(),
        ),
      _ => null,
    };

    return PopScope(
      canPop: !vm.isUnfinished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context);
      },
      child: Scaffold(
        backgroundColor: c.surface,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(
                points: quiz == null
                    ? null
                    : (vm.result?.points ?? quiz.todayPoints).total,
              ),
              if (quiz != null &&
                  (vm.status == QuizPlayStatus.playing ||
                      vm.status == QuizPlayStatus.finished))
                _Progress(
                  count: vm.questionCount,
                  filled: vm.status == QuizPlayStatus.finished
                      ? vm.questionCount
                      : vm.index + 1,
                ),
              Expanded(child: body),
              if (button != null) button,
            ],
          ),
        ),
      ),
    );
  }
}

/// Close, title and the points badge.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.points});

  /// Null until the server has said.
  final int? points;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.lg),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: s.quizClose,
            style: IconButton.styleFrom(
              backgroundColor: homeCardColor(c),
              foregroundColor: c.onSurface,
              fixedSize: const Size.square(AppSpacing.minTouch),
            ),
            icon: const Icon(Icons.close),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              s.guestDailyQuiz(AppConfig.cityShort),
              textAlign: TextAlign.center,
              style: AppTextStyles.textTheme.titleMedium
                  ?.copyWith(color: c.onSurface),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (points == null)
            const SizedBox(width: AppSpacing.minTouch)
          else
            HomeChip(
              label: s.quizPoints(points!),
              background: extra.accent,
              foreground: extra.onAccent,
              mono: true,
            ),
        ],
      ),
    );
  }
}

/// One segment per question, filled up to the current one.
class _Progress extends StatelessWidget {
  const _Progress({required this.count, required this.filled});

  final int count;
  final int filled;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AnimatedContainer(
                duration: AppMotion.surfaceEnter,
                height: 8,
                decoration: BoxDecoration(
                  color: i < filled ? c.primary : c.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.xl),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: BrandConfig.navy,
          foregroundColor: BrandConfig.onNavy,
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.textTheme.labelLarge,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Error or "not ready" in place of the questions.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: c.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(text,
                textAlign: TextAlign.center,
                style: AppTextStyles.textTheme.bodyLarge
                    ?.copyWith(color: c.onSurfaceVariant)),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.primary,
                  side: BorderSide(color: c.outlineVariant),
                  minimumSize: const Size(120, AppSpacing.minTouch),
                  shape: const StadiumBorder(),
                ),
                child: Text(AppLocalizations.of(context).exploreRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
