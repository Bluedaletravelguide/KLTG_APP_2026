import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Opens a place in the device's Maps app.
///
/// Prefers an explicit maps link from the API (e.g. `locationurl`). If there
/// is none, or the stored value is a plain address rather than a URL, it
/// falls back to a Maps search for that address — Apple Maps on iOS, Google
/// Maps (app if installed, otherwise browser) everywhere else.
class MapsService {
  // "goo.gl/maps/x": a link saved without its https://.
  static final _bareLink = RegExp(r'^(?:[\w-]+\.)+[a-zA-Z]{2,}/\S*$');

  /// [value] as a link, or null if it's ordinary text.
  static Uri? _asLink(String value) {
    final text = value.trim();
    final uri =
        Uri.tryParse(_bareLink.hasMatch(text) ? 'https://$text' : text);
    return uri != null && const {'http', 'https', 'geo'}.contains(uri.scheme)
        ? uri
        : null;
  }

  static bool _isUrl(String value) => _asLink(value) != null;

  /// Maps search text: "title, address", or just the address when it already
  /// contains the title.
  static String searchQuery({String title = '', required String address}) {
    final name = title.trim();
    final place = address.trim();
    if (name.isEmpty || place.toLowerCase().contains(name.toLowerCase())) {
      return place;
    }
    return '$name, $place';
  }

  static Future<bool> open({
    String title = '',
    String address = '',
    String mapsUrl = '',
  }) async {
    final candidates = <Uri>[];
    final mapsLink = _asLink(mapsUrl);
    if (mapsLink != null) candidates.add(mapsLink);
    // Some rows store the link in the address field itself.
    final addressLink = _asLink(address);
    if (addressLink != null) candidates.add(addressLink);
    if (address.trim().isNotEmpty && addressLink == null) {
      final encoded =
          Uri.encodeComponent(searchQuery(title: title, address: address));
      if (Platform.isIOS) {
        candidates.add(Uri.parse('https://maps.apple.com/?q=$encoded'));
      } else {
        candidates.add(Uri.parse('geo:0,0?q=$encoded'));
      }
      candidates.add(Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$encoded'));
    }

    for (final uri in candidates) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          return true;
        }
      } catch (_) {
        // Try the next candidate.
      }
    }
    return false;
  }

  /// The text to show for a location: the address if it's human-readable,
  /// otherwise empty (a raw URL isn't a useful thing to display).
  static String displayAddress(String address) =>
      _isUrl(address) ? '' : address.trim();
}
