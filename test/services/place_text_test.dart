import 'package:flutter_test/flutter_test.dart';
import 'package:kltheguide/services/maps_service.dart';
import 'package:kltheguide/services/place_text.dart';

void main() {
  group('PlaceText.display', () {
    final cases = <String, (String, String)>{
      '&#039;': ('KL&#039;s oldest', "KL's oldest"),
      '&amp;': ('F1 &amp; F6', 'F1 & F6'),
      '&quot;': ('the &quot;Pearl&quot;', 'the "Pearl"'),
      '&nbsp;': ('Batu&nbsp;Caves&nbsp;', 'Batu Caves'),
      r"\'": (r"island\'s reefs", "island's reefs"),
      'HTML tags': ('<p class="a">Old <b>mosque</b></p>', 'Old mosque'),
      'scripts and comments': ('Hi<!-- x --><script>a()</script>', 'Hi'),
      'less-than sign': ('Children < 12 enter free', 'Children < 12 enter free'),
      'bare ampersand': ('A&W, Food & Drinks', 'A&W, Food & Drinks'),
      'whole "null"': (' null ', ''),
      '"null" in a sentence': ('A null result', 'A null result'),
      'outer spaces': ('  Merdeka Square\r\n', 'Merdeka Square'),
      'real line breaks': ('One\n\nTwo\r\nThree', 'One\n\nTwo\nThree'),
      r'literal \n': (r'One\nTwo\r\nThree', 'One\nTwo\nThree'),
      '<br> and </p>': ('One<br>\nTwo<br/>Three</p><p>Four',
          'One\nTwo\nThree\nFour'),
    };
    cases.forEach((name, c) {
      test(name, () => expect(PlaceText.display(c.$1), c.$2));
    });
  });

  group('PlaceText.link', () {
    test('decodes &amp; and trims', () {
      expect(PlaceText.link(' https://goo.gl/maps/x?coh=178573&amp;entry=tt '),
          'https://goo.gl/maps/x?coh=178573&entry=tt');
    });
    test('changes nothing else', () {
      const url = r'https://x.com/?a=1&copy=2&q=<b>%20\n';
      expect(PlaceText.link(url), url);
    });
    test('whole "null" is empty', () => expect(PlaceText.link('null'), ''));
  });

  test('displayAddress hides links but keeps addresses', () {
    expect(MapsService.displayAddress('https://goo.gl/maps/x'), '');
    expect(MapsService.displayAddress('maps.app.goo.gl/x'), '');
    expect(MapsService.displayAddress('No. 9, Jalan 7/2, KL'),
        'No. 9, Jalan 7/2, KL');
  });

  group('MapsService.searchQuery', () {
    test('joins title and address', () {
      expect(MapsService.searchQuery(title: 'Masjid Negara', address: 'Jalan Perdana'),
          'Masjid Negara, Jalan Perdana');
    });
    test('does not repeat a title already in the address', () {
      expect(MapsService.searchQuery(title: 'Leo Hotel', address: 'Leo hotel, KL'),
          'Leo hotel, KL');
    });
  });
}
