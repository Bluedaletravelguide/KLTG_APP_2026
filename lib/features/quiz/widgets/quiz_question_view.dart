import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/cache/app_image_cache.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/quiz/quiz_play_view_model.dart';
import 'package:kltheguide/l10n/category_names.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// One question: text, optional image, options A–D, then the hint or the
/// explanation. Give it a key per question, so scrolling starts at the top.
class QuizQuestionView extends StatefulWidget {
  const QuizQuestionView({super.key, required this.vm, required this.onPick});

  final QuizPlayViewModel vm;
  final ValueChanged<String> onPick;

  @override
  State<QuizQuestionView> createState() => _QuizQuestionViewState();
}

class _QuizQuestionViewState extends State<QuizQuestionView> {
  final ScrollController _scroll = ScrollController();
  bool _revealed = false;

  @override
  void didUpdateWidget(QuizQuestionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.vm.isSolved || _revealed) return;
    _revealed = true;
    // The explanation may be below the fold.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: AppMotion.surfaceEnter,
          curve: AppMotion.surfaceEnterCurve);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final question = vm.question;
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;

    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.page, vertical: AppSpacing.lg),
        child: ConstrainedBox(
          // Centred when it fits, as in the design.
          constraints: BoxConstraints(
              minHeight: (box.maxHeight - 2 * AppSpacing.lg)
                  .clamp(0, double.infinity)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [
                  s.quizStep(vm.index + 1, vm.questionCount),
                  if (question.category.isNotEmpty)
                    categoryName(s, question.category),
                ].join(' · '),
                style: text.labelMedium?.copyWith(color: c.secondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                header: true,
                child: Text(question.question,
                    style: text.headlineMedium?.copyWith(color: c.onSurface)),
              ),
              if (question.image.isNotEmpty) _QuestionImage(question.image),
              const SizedBox(height: AppSpacing.xl),
              for (final (i, option) in question.options.entries.indexed) ...[
                if (i > 0) const SizedBox(height: 10), // gap-2.5
                _OptionTile(
                  label: '${option.key.toUpperCase()}. ${option.value}',
                  state: option.key == vm.solvedOption
                      ? _OptionState.correct
                      : vm.wrongOptions.contains(option.key)
                          ? _OptionState.wrong
                          : option.key == vm.sendingOption
                              ? _OptionState.sending
                              : _OptionState.idle,
                  onTap: vm.canPick(option.key)
                      ? () => widget.onPick(option.key)
                      : null,
                ),
              ],
              if (vm.isSolved) ...[
                const SizedBox(height: AppSpacing.xl),
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: extra.successContainer,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text: s.quizSpotOn,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        if (vm.explanation.isNotEmpty)
                          TextSpan(text: ' ${vm.explanation}'),
                      ]),
                      style: text.bodyMedium
                          ?.copyWith(color: extra.onSuccessContainer),
                    ),
                  ),
                ),
              ] else if (vm.wrongOptions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  liveRegion: true,
                  child: Text(s.quizTryAgain,
                      style: text.labelLarge?.copyWith(color: c.error)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The question's picture; takes no space if it can't be loaded.
class _QuestionImage extends StatelessWidget {
  const _QuestionImage(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width - 2 * AppSpacing.page;
    Widget framed(Widget child) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: AspectRatio(aspectRatio: 16 / 9, child: child),
          ),
        );
    return ExcludeSemantics(
      child: CachedNetworkImage(
        cacheManager: AppImageCache.instance,
        imageUrl: url,
        memCacheWidth: AppImageCache.coverCacheWidth(context,
            width: width, height: width * 9 / 16),
        imageBuilder: (_, image) =>
            framed(Image(image: image, fit: BoxFit.cover)),
        placeholder: (context, _) => framed(
            ColoredBox(color: context.tokenColors.surfaceContainerHigh)),
        errorWidget: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}

enum _OptionState { idle, sending, wrong, correct }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;

  /// Null: can't be tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final base = c.brightness == Brightness.dark
        ? c.surfaceContainerLow
        : c.surfaceContainerLowest;

    final (Color fill, Color border, Widget? icon, String? status) =
        switch (state) {
      _OptionState.wrong => (
          Color.alphaBlend(c.errorContainer.withValues(alpha: 0.6), base),
          c.error,
          Icon(Icons.close, size: 20, color: c.error),
          s.quizWrongAnswer,
        ),
      _OptionState.correct => (
          Color.alphaBlend(
              extra.successContainer.withValues(alpha: 0.5), base),
          extra.success,
          Icon(Icons.check, size: 20, color: extra.success),
          s.quizCorrectAnswer,
        ),
      _OptionState.sending => (
          base,
          c.primary,
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: c.primary),
          ),
          null,
        ),
      _OptionState.idle => (
          base,
          c.outlineVariant.withValues(alpha: 0.6),
          null,
          null,
        ),
    };

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: status == null ? label : '$label, $status',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: fill,
        animationDuration: AppMotion.stateChange,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label,
                        style: AppTextStyles.textTheme.titleMedium
                            ?.copyWith(color: c.onSurface)),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    icon,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
