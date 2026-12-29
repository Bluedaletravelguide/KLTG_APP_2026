import 'package:kltheguide/l10n/l10n.dart';

/// The app's language, sent with every call to our backend so the server
/// can answer in it: a `lang` POST field and an `Accept-Language` header.
/// `ApiClient` adds them itself; these are for the older code that still
/// posts directly. Never sent to third-party APIs.
Map<String, String> get apiLanguageFields => {'lang': CurrentLanguage.code};

Map<String, String> get apiLanguageHeaders =>
    {'Accept-Language': CurrentLanguage.code};
