/// The names and feature switches of this "The Guide" app: the one file to
/// change (later: one per flavor) when reusing the app for another city.
///
/// Translated texts never contain the city or brand: they have placeholders
/// ("Daily {city} Quiz") filled from here. Colours, images, legal links and
/// the city's clock are in `brand_config.dart`.
abstract final class AppConfig {
  // Names used in texts
  static const appName = 'KL The Guide';

  /// "Free for everyone visiting KL".
  static const cityShort = 'KL';
  static const cityFull = 'Kuala Lumpur';

  /// The stamp collection's name; not translated.
  static const passportName = '$cityShort Passport';

  /// What a member is called until a name is known ("KL Buddy member").
  static const memberProgramName = '$cityShort Buddy';

  /// The member newsletter's name ("Also stop the KL Weekly Newsletter").
  static const newsletterName = '$cityShort Weekly Newsletter';

  /// The company named in the sign-in legal line and the copyright.
  static const companyName = 'Bluedale';

  static const website = 'kltheguide.com.my';

  /// For orders from outside the country and questions about an order.
  static const orderEmail = 'enquiry@bluedale.com.my';

  /// Local greeting on the Welcome screen ("Selamat Datang, Aisyah!"), the
  /// same in every app language.
  static const localWelcome = 'Selamat Datang';

  /// Local "Well done!" on the quiz result, the same in every language.
  static const localWellDone = 'Hebat!';

  // Feature switches

  /// "Prefer the physical copy?" popup (purchase_book_popup.dart). When
  /// false, none of its triggers fire: app launch, bottom-tab switches and
  /// new pages. The popup code itself is kept so it can be turned back on.
  static const bool enableBookPopup = false;
}
