import 'package:flutter/material.dart';

/// Tells the tabs' pages how much of their bottom the dock covers.
///
/// `Scaffold.extendBody` only sets the body's `padding`. Pages with their
/// own Scaffold place floating buttons by `viewPadding`, so that is set too.
/// With the keyboard open the dock is behind it and covers nothing.
class DockInsets extends StatelessWidget {
  const DockInsets({
    super.key,
    required this.keyboardOpen,
    required this.theme,
    required this.child,
  });

  final bool keyboardOpen;

  /// The theme above the shell's own AppTextTheme.
  final ThemeData theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottom = keyboardOpen ? 0.0 : media.padding.bottom;
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(bottom: bottom),
        viewPadding: media.viewPadding.copyWith(bottom: bottom),
      ),
      child: Theme(data: theme, child: child),
    );
  }
}
