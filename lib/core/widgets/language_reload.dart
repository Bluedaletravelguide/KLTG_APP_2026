import 'package:flutter/widgets.dart';

/// Calls [onChanged] when the app's language changes, to ask the server
/// for its texts again in the new language.
///
/// On screen, that is at once. A page that is covered (by Settings, where
/// the language is chosen) or in a hidden tab waits until it is shown
/// again, so only visible pages cause requests.
class LanguageReload extends StatefulWidget {
  const LanguageReload({
    super.key,
    required this.onChanged,
    required this.child,
  });

  final VoidCallback onChanged;
  final Widget child;

  @override
  State<LanguageReload> createState() => _LanguageReloadState();
}

class _LanguageReloadState extends State<LanguageReload> {
  /// The language the page's data was last asked for in.
  String? _loaded;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = Localizations.maybeLocaleOf(context)?.languageCode;
    // Off for covered pages and hidden tabs.
    final shown = TickerMode.valuesOf(context).enabled;
    _loaded ??= current;
    if (!shown || current == _loaded) return;
    _loaded = current;
    // Not during a build: view models notify as soon as they start loading.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onChanged();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
