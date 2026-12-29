import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';

/// Gives the redesigned screens the design's text theme, so that buttons,
/// dialogs, form fields and snackbars use its font too. Only the text
/// changes: colours stay those of the theme above. Pages that aren't
/// redesigned yet aren't wrapped, and keep their fonts.
class AppTextTheme extends StatelessWidget {
  const AppTextTheme({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// False: the theme above, unchanged.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final onSurface = base.colorScheme.onSurface;
    return Theme(
      data: enabled
          ? base.copyWith(
              textTheme: AppTextStyles.textTheme
                  .apply(bodyColor: onSurface, displayColor: onSurface))
          : base,
      child: child,
    );
  }
}

/// A [MaterialPageRoute] for a redesigned page: see [AppTextTheme].
class AppPageRoute<T> extends MaterialPageRoute<T> {
  AppPageRoute({required super.builder, super.settings});

  @override
  Widget buildContent(BuildContext context) =>
      AppTextTheme(child: Builder(builder: builder));
}

/// For layouts that need more room at the phone's larger text sizes.
extension TextSizeX on BuildContext {
  double get _textScale => MediaQuery.textScalerOf(this).scale(14) / 14;

  bool get hasLargeText => _textScale > 1.25;
  bool get hasHugeText => _textScale > 1.6;
}
