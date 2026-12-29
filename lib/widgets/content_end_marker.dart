import 'package:kltheguide/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/home_page_v2.dart';

/// Centered "-END-" label shown after the last paragraph / item of every
/// content and article page, so readers know they've reached the bottom.
class ContentEndMarker extends StatelessWidget {
  final EdgeInsetsGeometry padding;

  const ContentEndMarker({
    super.key,
    this.padding = const EdgeInsets.symmetric(vertical: 16),
  });

  @override
  Widget build(BuildContext context) {
    final palette = HomePalette.of(context);
    return Padding(
      padding: padding,
      child: Center(
        child: Semantics(
          label: context.l10n.contentEnd,
          child: ExcludeSemantics(
            child: Text(
              context.l10n.contentEndMark,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Raleway',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
