import 'package:html/parser.dart' as html_parser;

/// Cleans CMS text and links for listing cards.
///
/// For display and for opening links only. Never use the result as a key or
/// for matching: Add to Trip dedupes on the raw title and Search matches on
/// the raw title and address.
class PlaceText {
  // Semicolon required, so a link's "&copy=1" parameter is left alone.
  static final _entity = RegExp(r'&(?:#\d+|#[xX][0-9a-fA-F]+|[a-zA-Z]\w*);');
  static final _hiddenBlock = RegExp(
      r'<!--.*?-->|<(script|style)\b[^>]*>.*?</\1\s*>',
      caseSensitive: false,
      dotAll: true);
  // A line-breaking tag, plus the source newline right after it, if any.
  static final _breakTag = RegExp(
      r'(?:<br\s*/?>|</(?:p|div|li|tr|h[1-6])\s*>)[ \t]*\n?',
      caseSensitive: false);
  static final _tag = RegExp(r'</?[a-zA-Z][^>]*>');

  /// Readable text: tags removed, entities decoded, line breaks kept.
  static String display(String raw) {
    if (_isNull(raw)) return '';
    final text = raw
        .replaceAll('\r\n', '\n')
        .replaceAll(r'\r\n', '\n')
        .replaceAll(r'\n', '\n')
        .replaceAll(r"\'", "'")
        .replaceAll(r'\"', '"')
        .replaceAll(_hiddenBlock, '')
        .replaceAll(_breakTag, '\n')
        .replaceAll(_tag, '');
    return _decodeEntities(text).replaceAll('\u00a0', ' ').trim();
  }

  /// A link with entities decoded and outer spaces trimmed, nothing else.
  static String link(String raw) =>
      _isNull(raw) ? '' : _decodeEntities(raw).trim();

  static bool _isNull(String raw) => raw.trim() == 'null';

  static String _decodeEntities(String text) => text.replaceAllMapped(
      _entity, (m) => html_parser.parseFragment(m[0]!).text ?? m[0]!);
}
