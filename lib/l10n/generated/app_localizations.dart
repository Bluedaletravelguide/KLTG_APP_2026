import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fil.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_th.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fil'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('ms'),
    Locale('pt'),
    Locale('ru'),
    Locale('ta'),
    Locale('th'),
    Locale('zh')
  ];

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLess;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read More'**
  String get readMore;

  /// No description provided for @pickALanguage.
  ///
  /// In en, this message translates to:
  /// **'Pick a Language'**
  String get pickALanguage;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get accentColor;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @promotionalPopups.
  ///
  /// In en, this message translates to:
  /// **'Promotional Popups'**
  String get promotionalPopups;

  /// No description provided for @showAdsAndVoucher.
  ///
  /// In en, this message translates to:
  /// **'Show ad and voucher popups on launch'**
  String get showAdsAndVoucher;

  /// No description provided for @pushNotification.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotification;

  /// No description provided for @getAlertForNew.
  ///
  /// In en, this message translates to:
  /// **'Get alerts for new vouchers, events, and updates'**
  String get getAlertForNew;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @blog.
  ///
  /// In en, this message translates to:
  /// **'Blog'**
  String get blog;

  /// No description provided for @ebook.
  ///
  /// In en, this message translates to:
  /// **'E-Book'**
  String get ebook;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version of the app is available. Please update to enjoy new features.'**
  String get updateAvailable;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @shopLikeLocals.
  ///
  /// In en, this message translates to:
  /// **'Shop Like Locals'**
  String get shopLikeLocals;

  /// No description provided for @placesToStay.
  ///
  /// In en, this message translates to:
  /// **'Places To Stay'**
  String get placesToStay;

  /// No description provided for @spaTime.
  ///
  /// In en, this message translates to:
  /// **'Spa Time'**
  String get spaTime;

  /// No description provided for @medicalTourism.
  ///
  /// In en, this message translates to:
  /// **'Medical Tourism'**
  String get medicalTourism;

  /// No description provided for @travelTips.
  ///
  /// In en, this message translates to:
  /// **'Travel Tips'**
  String get travelTips;

  /// No description provided for @ourCompany.
  ///
  /// In en, this message translates to:
  /// **'Our Company'**
  String get ourCompany;

  /// No description provided for @findUs.
  ///
  /// In en, this message translates to:
  /// **'Find Us'**
  String get findUs;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version: {version}+{buildNumber}'**
  String appVersion(String version, String buildNumber);

  /// No description provided for @errorLoadingVersion.
  ///
  /// In en, this message translates to:
  /// **'Error loading version'**
  String get errorLoadingVersion;

  /// No description provided for @islands.
  ///
  /// In en, this message translates to:
  /// **'Islands'**
  String get islands;

  /// No description provided for @hillStation.
  ///
  /// In en, this message translates to:
  /// **'Hill Station'**
  String get hillStation;

  /// No description provided for @waterfall.
  ///
  /// In en, this message translates to:
  /// **'Waterfall'**
  String get waterfall;

  /// No description provided for @hiking.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get hiking;

  /// No description provided for @extremeSports.
  ///
  /// In en, this message translates to:
  /// **'Extreme Sports'**
  String get extremeSports;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'Whatsapp'**
  String get whatsapp;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What To Do'**
  String get whatToDo;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @historicalSites.
  ///
  /// In en, this message translates to:
  /// **'Historical Sites'**
  String get historicalSites;

  /// No description provided for @parks.
  ///
  /// In en, this message translates to:
  /// **'Parks'**
  String get parks;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @placesOfWorship.
  ///
  /// In en, this message translates to:
  /// **'Places Of Worship'**
  String get placesOfWorship;

  /// No description provided for @muslim.
  ///
  /// In en, this message translates to:
  /// **'Muslim'**
  String get muslim;

  /// No description provided for @buddhistTao.
  ///
  /// In en, this message translates to:
  /// **'Buddhist/Tao'**
  String get buddhistTao;

  /// No description provided for @hindu.
  ///
  /// In en, this message translates to:
  /// **'Hindu'**
  String get hindu;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @whatToEat.
  ///
  /// In en, this message translates to:
  /// **'What To Eat'**
  String get whatToEat;

  /// No description provided for @streetFood.
  ///
  /// In en, this message translates to:
  /// **'Street Food'**
  String get streetFood;

  /// No description provided for @cafes.
  ///
  /// In en, this message translates to:
  /// **'Cafes'**
  String get cafes;

  /// No description provided for @restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @operatingHours.
  ///
  /// In en, this message translates to:
  /// **'Operating Hours'**
  String get operatingHours;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @nightLife.
  ///
  /// In en, this message translates to:
  /// **'Night Life'**
  String get nightLife;

  /// No description provided for @bars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get bars;

  /// No description provided for @nightMarket.
  ///
  /// In en, this message translates to:
  /// **'Night Market'**
  String get nightMarket;

  /// No description provided for @sightseeing.
  ///
  /// In en, this message translates to:
  /// **'Sightseeing'**
  String get sightseeing;

  /// No description provided for @mustVisit.
  ///
  /// In en, this message translates to:
  /// **'Must Visit'**
  String get mustVisit;

  /// No description provided for @museums.
  ///
  /// In en, this message translates to:
  /// **'Museums'**
  String get museums;

  /// No description provided for @lrtTitle.
  ///
  /// In en, this message translates to:
  /// **'Light Rail Transit (LRT)'**
  String get lrtTitle;

  /// No description provided for @mrtTitle.
  ///
  /// In en, this message translates to:
  /// **'Mass Rapid Transit (MRT)'**
  String get mrtTitle;

  /// No description provided for @mrtDescription.
  ///
  /// In en, this message translates to:
  /// **'The Mass Rapid Transit (MRT) is divided into two lines; the first is the Sungai Buloh-Kajang line that is 51km-long with 31 stations along its route. All the stations start operating at 6.00 am daily. Closing times vary based on respective stations. A single journey is priced at RM1.20 and upwards. Helpline: 1800-82-6868'**
  String get mrtDescription;

  /// No description provided for @ktmKomuterTitle.
  ///
  /// In en, this message translates to:
  /// **'KTM Komuter'**
  String get ktmKomuterTitle;

  /// No description provided for @ktmKomuterDescription.
  ///
  /// In en, this message translates to:
  /// **'The oldest rail system in Malaysia, the KTM is catered more for the locals rather than tourists. It acts as a cheaper travel alternative to longer destinations. The lines are divided into two: Rawang - Pelabuhan Klang and Batu Caves - Seremban. Helpline: 03-2267 1200'**
  String get ktmKomuterDescription;

  /// No description provided for @klMonorailTitle.
  ///
  /// In en, this message translates to:
  /// **'KL Monorail'**
  String get klMonorailTitle;

  /// No description provided for @rapidKLBusTitle.
  ///
  /// In en, this message translates to:
  /// **'RapidKL Bus'**
  String get rapidKLBusTitle;

  /// No description provided for @rapidKLBusDescription.
  ///
  /// In en, this message translates to:
  /// **'The RapidKL Bus is commonly seen at most train stations and usually acts as a transit-based mode of transportation for passengers to directly get to their preferred destinations. Each trip on the bus can cost up to RM5.00 per trip which can be paid by using exact change or through tapping your Touch n’ Go card upon entry and exit. Helpline: 03-7885 2585'**
  String get rapidKLBusDescription;

  /// No description provided for @weatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weatherTitle;

  /// No description provided for @timeZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Time Zone'**
  String get timeZoneTitle;

  /// No description provided for @timeZoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Standard Malaysian time is 8 hours ahead of GMT (GMT +8).'**
  String get timeZoneDescription;

  /// No description provided for @currencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyTitle;

  /// No description provided for @currencyDescription.
  ///
  /// In en, this message translates to:
  /// **'Malaysia’s currency unit is divided into two. The term Ringgit Malaysia (RM) is used to refer to paper money. The denominations are RM1, RM5, RM10, RM 20, RM 50 and RM100. Whereas the coins are referred to as sen (cents). The denominations are 5 sen, 10 sen, 20 sen and 50 sen.'**
  String get currencyDescription;

  /// No description provided for @visaAndPassportTitle.
  ///
  /// In en, this message translates to:
  /// **'Visa and Passport'**
  String get visaAndPassportTitle;

  /// No description provided for @visaAndPassportDescription.
  ///
  /// In en, this message translates to:
  /// **'Passports must be valid for at least 6 months at the time of entry. Visa requirements vary from time to time, so it is best to check with the Malaysian embassy or consulate or the Immigration Department website.'**
  String get visaAndPassportDescription;

  /// No description provided for @healthcare.
  ///
  /// In en, this message translates to:
  /// **'Healthcare'**
  String get healthcare;

  /// No description provided for @dental.
  ///
  /// In en, this message translates to:
  /// **'Dental'**
  String get dental;

  /// No description provided for @dermatologist.
  ///
  /// In en, this message translates to:
  /// **'Dermatologist'**
  String get dermatologist;

  /// No description provided for @ophthalmologist.
  ///
  /// In en, this message translates to:
  /// **'Ophthalmologist'**
  String get ophthalmologist;

  /// No description provided for @plasticSurgery.
  ///
  /// In en, this message translates to:
  /// **'Plastic Surgery'**
  String get plasticSurgery;

  /// No description provided for @placesToShop.
  ///
  /// In en, this message translates to:
  /// **'Places To Shop'**
  String get placesToShop;

  /// No description provided for @topPlacesToStay.
  ///
  /// In en, this message translates to:
  /// **'Top Places to Stay'**
  String get topPlacesToStay;

  /// No description provided for @hotels.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get hotels;

  /// No description provided for @budgetHotels.
  ///
  /// In en, this message translates to:
  /// **'Budget Hotels'**
  String get budgetHotels;

  /// No description provided for @backpackersLodge.
  ///
  /// In en, this message translates to:
  /// **'Backpackers Lodge'**
  String get backpackersLodge;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Events'**
  String get upcomingEvents;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get error;

  /// No description provided for @vouchers.
  ///
  /// In en, this message translates to:
  /// **'Vouchers'**
  String get vouchers;

  /// No description provided for @maps.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get maps;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingGuestName.
  ///
  /// In en, this message translates to:
  /// **'traveller'**
  String get greetingGuestName;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @exploreAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get exploreAll;

  /// No description provided for @exploreMyTrip.
  ///
  /// In en, this message translates to:
  /// **'My Trip'**
  String get exploreMyTrip;

  /// No description provided for @exploreCategories.
  ///
  /// In en, this message translates to:
  /// **'Explore categories'**
  String get exploreCategories;

  /// No description provided for @exploreEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Pull down to refresh.'**
  String get exploreEmpty;

  /// No description provided for @exploreOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing saved places.'**
  String get exploreOffline;

  /// No description provided for @exploreLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load places. Check your connection and try again.'**
  String get exploreLoadError;

  /// No description provided for @exploreRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get exploreRetry;

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestMode;

  /// No description provided for @guestExplorerName.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get guestExplorerName;

  /// No description provided for @guestSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places, food, events...'**
  String get guestSearchHint;

  /// No description provided for @guestBecomeMember.
  ///
  /// In en, this message translates to:
  /// **'Become a member, it\'s free'**
  String get guestBecomeMember;

  /// No description provided for @guestMemberPitch.
  ///
  /// In en, this message translates to:
  /// **'Free to join. Landmark stamps and a daily quiz are coming soon.'**
  String get guestMemberPitch;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @guestPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Free & Member Preview'**
  String get guestPreviewTitle;

  /// No description provided for @guestPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tap locked item'**
  String get guestPreviewHint;

  /// No description provided for @guestOpenForGuests.
  ///
  /// In en, this message translates to:
  /// **'Open for guests'**
  String get guestOpenForGuests;

  /// No description provided for @guestSignInToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Sign in to unlock'**
  String get guestSignInToUnlock;

  /// No description provided for @guestUnlockFeature.
  ///
  /// In en, this message translates to:
  /// **'Sign in free to unlock {feature}.'**
  String guestUnlockFeature(String feature);

  /// No description provided for @guestOtherSignIn.
  ///
  /// In en, this message translates to:
  /// **'Other sign-in options'**
  String get guestOtherSignIn;

  /// No description provided for @guestNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get guestNotNow;

  /// No description provided for @placeBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get placeBack;

  /// No description provided for @placeSave.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get placeSave;

  /// No description provided for @placeUnsave.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get placeUnsave;

  /// No description provided for @placeSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get placeSavedToast;

  /// No description provided for @placeRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get placeRemovedToast;

  /// No description provided for @placeOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get placeOpenNow;

  /// No description provided for @placeClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get placeClosed;

  /// No description provided for @placeOpenInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get placeOpenInMaps;

  /// No description provided for @placeAddToTrip.
  ///
  /// In en, this message translates to:
  /// **'Add to My Trip'**
  String get placeAddToTrip;

  /// No description provided for @placeChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Add to which day?'**
  String get placeChooseDay;

  /// No description provided for @placeNewDay.
  ///
  /// In en, this message translates to:
  /// **'New day'**
  String get placeNewDay;

  /// No description provided for @placeDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No places yet} =1{1 place} other{{count} places}}'**
  String placeDayCount(int count);

  /// No description provided for @placeAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get placeAlreadyAdded;

  /// No description provided for @placeAddedToDay.
  ///
  /// In en, this message translates to:
  /// **'Added to {day}'**
  String placeAddedToDay(String day);

  /// No description provided for @placeAlreadyInDay.
  ///
  /// In en, this message translates to:
  /// **'Already in {day}'**
  String placeAlreadyInDay(String day);

  /// No description provided for @placeViewTrip.
  ///
  /// In en, this message translates to:
  /// **'View trip'**
  String get placeViewTrip;

  /// No description provided for @placePhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo {current} of {total}'**
  String placePhotoOf(int current, int total);

  /// No description provided for @tripAddDay.
  ///
  /// In en, this message translates to:
  /// **'Add day'**
  String get tripAddDay;

  /// No description provided for @tripDayTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated {day} total'**
  String tripDayTotal(String day);

  /// No description provided for @tripTotal.
  ///
  /// In en, this message translates to:
  /// **'Trip total {amount}'**
  String tripTotal(String amount);

  /// No description provided for @tripEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trip is empty'**
  String get tripEmptyTitle;

  /// No description provided for @tripEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open any place and tap Add to My Trip to plan your days here.'**
  String get tripEmptyBody;

  /// No description provided for @tripDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day yet.'**
  String get tripDayEmpty;

  /// No description provided for @tripExplorePlaces.
  ///
  /// In en, this message translates to:
  /// **'Explore places'**
  String get tripExplorePlaces;

  /// No description provided for @tripAddCost.
  ///
  /// In en, this message translates to:
  /// **'Add cost'**
  String get tripAddCost;

  /// No description provided for @tripCostTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost'**
  String get tripCostTitle;

  /// No description provided for @tripCostInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 25 or 25.50'**
  String get tripCostInvalid;

  /// No description provided for @tripCostTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That amount is too large'**
  String get tripCostTooLarge;

  /// No description provided for @tripSetReminder.
  ///
  /// In en, this message translates to:
  /// **'Set reminder'**
  String get tripSetReminder;

  /// No description provided for @tripChangeReminder.
  ///
  /// In en, this message translates to:
  /// **'Change reminder'**
  String get tripChangeReminder;

  /// No description provided for @tripRemoveReminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get tripRemoveReminder;

  /// No description provided for @tripReminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder {time}'**
  String tripReminderOn(String time);

  /// No description provided for @tripReminderSet.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {time}'**
  String tripReminderSet(String time);

  /// No description provided for @tripReminderRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reminder removed'**
  String get tripReminderRemoved;

  /// No description provided for @tripReminderPast.
  ///
  /// In en, this message translates to:
  /// **'Choose a time in the future'**
  String get tripReminderPast;

  /// No description provided for @tripReminderBody.
  ///
  /// In en, this message translates to:
  /// **'On your trip plan: {day}'**
  String tripReminderBody(String day);

  /// No description provided for @tripReminderChannel.
  ///
  /// In en, this message translates to:
  /// **'Trip reminders'**
  String get tripReminderChannel;

  /// No description provided for @tripMoveToDay.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get tripMoveToDay;

  /// No description provided for @tripChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Move to which day?'**
  String get tripChooseDay;

  /// No description provided for @tripMovedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {day}'**
  String tripMovedTo(String day);

  /// No description provided for @tripRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove from trip'**
  String get tripRemoveItem;

  /// No description provided for @tripRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {title}'**
  String tripRemoved(String title);

  /// No description provided for @tripRemoveDay.
  ///
  /// In en, this message translates to:
  /// **'Remove {day}'**
  String tripRemoveDay(String day);

  /// No description provided for @tripRemoveDayBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{This day has no places.} =1{This removes 1 place from your trip.} other{This removes {count} places from your trip.}}'**
  String tripRemoveDayBody(int count);

  /// No description provided for @tripShare.
  ///
  /// In en, this message translates to:
  /// **'Share trip'**
  String get tripShare;

  /// No description provided for @tripReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get tripReorder;

  /// No description provided for @tripMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get tripMore;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get actionSettings;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileMyTrip.
  ///
  /// In en, this message translates to:
  /// **'My Trip itinerary'**
  String get profileMyTrip;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy settings'**
  String get profilePrivacy;

  /// No description provided for @profilePrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'Manage how ads use your data'**
  String get profilePrivacyHint;

  /// No description provided for @profilePrivacyNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'No privacy choices are needed for your region.'**
  String get profilePrivacyNotNeeded;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// No description provided for @deleteAccountWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone'**
  String get deleteAccountWarningTitle;

  /// No description provided for @deleteAccountWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Once your account is deleted it can\'t be recovered. To use member features again you\'ll need to create a new account.'**
  String get deleteAccountWarningBody;

  /// No description provided for @deleteAccountWhatHeading.
  ///
  /// In en, this message translates to:
  /// **'What gets deleted'**
  String get deleteAccountWhatHeading;

  /// No description provided for @deleteAccountItemProfile.
  ///
  /// In en, this message translates to:
  /// **'Your account and profile: name, email, age group, country and interests'**
  String get deleteAccountItemProfile;

  /// No description provided for @deleteAccountItemSignIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in to this account with email, Google or Apple'**
  String get deleteAccountItemSignIn;

  /// No description provided for @deleteAccountKept.
  ///
  /// In en, this message translates to:
  /// **'Trips and bookmarks saved on this device stay on this device.'**
  String get deleteAccountKept;

  /// No description provided for @deleteAccountPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm.'**
  String get deleteAccountPasswordHelper;

  /// No description provided for @deleteAccountNewsletter.
  ///
  /// In en, this message translates to:
  /// **'Also stop the {newsletter}'**
  String deleteAccountNewsletter(String newsletter);

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get deleteAccountDeleting;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted permanently. This can\'t be undone.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountConfirmAction;

  /// No description provided for @deleteAccountWebLink.
  ///
  /// In en, this message translates to:
  /// **'You can also delete your account on the web'**
  String get deleteAccountWebLink;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get deleteAccountSessionExpired;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Your account couldn\'t be deleted. Please try again.'**
  String get deleteAccountFailed;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'The Ultimate {city} Companion'**
  String splashTagline(String city);

  /// No description provided for @splashBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin your {city} journey'**
  String splashBegin(String city);

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSlideOf.
  ///
  /// In en, this message translates to:
  /// **'Slide {index} of {total}'**
  String onboardingSlideOf(int index, int total);

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Discover {city} like a local'**
  String onboardingSlide1Title(String city);

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In en, this message translates to:
  /// **'Curated heritage lanes, late-night Jalan Alor eats, urban spas, and weekend events across {city}.'**
  String onboardingSlide1Body(String city);

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Plan your days in {city}'**
  String onboardingSlide2Title(String city);

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'Find places in Explore, check the details, and add them to My Trip, day by day, with times and reminders.'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Read the guide, ask Travel Buddy'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Read the {appName} e-books in the app, and ask Travel Buddy, our AI assistant, for quick travel tips.'**
  String onboardingSlide3Body(String appName);

  /// No description provided for @profileComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get profileComingSoon;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogout;

  /// No description provided for @profileLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogoutTitle;

  /// No description provided for @profileLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved places and trip stay on this device.'**
  String get profileLogoutBody;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @profileDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileDisplayName;

  /// No description provided for @profileDisplayNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a display name'**
  String get profileDisplayNameRequired;

  /// No description provided for @profileAgeGroup.
  ///
  /// In en, this message translates to:
  /// **'Age group'**
  String get profileAgeGroup;

  /// No description provided for @profileAgeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose your age group'**
  String get profileAgeRequired;

  /// No description provided for @profileAgeBelow18.
  ///
  /// In en, this message translates to:
  /// **'Below 18'**
  String get profileAgeBelow18;

  /// No description provided for @profileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get profileCountry;

  /// No description provided for @profileCountryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select your country'**
  String get profileCountryRequired;

  /// No description provided for @profileSearchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search countries'**
  String get profileSearchCountry;

  /// No description provided for @profileNoCountry.
  ///
  /// In en, this message translates to:
  /// **'No countries found'**
  String get profileNoCountry;

  /// No description provided for @profileState.
  ///
  /// In en, this message translates to:
  /// **'State (optional)'**
  String get profileState;

  /// No description provided for @profileStateNone.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get profileStateNone;

  /// No description provided for @profileInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get profileInterests;

  /// No description provided for @profileInterestsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick as many as you like'**
  String get profileInterestsHint;

  /// No description provided for @profileInterestFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get profileInterestFood;

  /// No description provided for @profileInterestShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get profileInterestShopping;

  /// No description provided for @profileInterestAttractions.
  ///
  /// In en, this message translates to:
  /// **'Attractions'**
  String get profileInterestAttractions;

  /// No description provided for @profileInterestEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get profileInterestEvents;

  /// No description provided for @profileInterestNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get profileInterestNature;

  /// No description provided for @profileInterestCulture.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get profileInterestCulture;

  /// No description provided for @profileInterestNightlife.
  ///
  /// In en, this message translates to:
  /// **'Nightlife'**
  String get profileInterestNightlife;

  /// No description provided for @profilePointsStamps.
  ///
  /// In en, this message translates to:
  /// **'{points} pts · {stamps} Stamps'**
  String profilePointsStamps(int points, int stamps);

  /// No description provided for @profileSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved places ({count})'**
  String profileSavedPlaces(int count);

  /// No description provided for @profileDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get profileDarkMode;

  /// No description provided for @authFreeMembership.
  ///
  /// In en, this message translates to:
  /// **'Free membership'**
  String get authFreeMembership;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to {appName}'**
  String authSignInTitle(String appName);

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Free for everyone visiting {city}'**
  String authSignInSubtitle(String city);

  /// No description provided for @authBenefitStampsTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect landmark stamps'**
  String get authBenefitStampsTitle;

  /// No description provided for @authBenefitStampsBody.
  ///
  /// In en, this message translates to:
  /// **'Check in at {city} landmarks to fill your Passport.'**
  String authBenefitStampsBody(String city);

  /// No description provided for @authBenefitQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily {city} quiz'**
  String authBenefitQuizTitle(String city);

  /// No description provided for @authBenefitQuizBody.
  ///
  /// In en, this message translates to:
  /// **'Test what you know about {city} every day.'**
  String authBenefitQuizBody(String city);

  /// No description provided for @authBenefitNewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly {city} updates'**
  String authBenefitNewsTitle(String city);

  /// No description provided for @authBenefitNewsBody.
  ///
  /// In en, this message translates to:
  /// **'New places and events by email, only if you opt in.'**
  String get authBenefitNewsBody;

  /// No description provided for @authSignInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get authSignInWithApple;

  /// No description provided for @authContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get authContinueWithEmail;

  /// No description provided for @authExploreAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Explore as guest'**
  String get authExploreAsGuest;

  /// No description provided for @authLegal.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to {company}\'s {terms} and {privacy}.'**
  String authLegal(String company, String terms, String privacy);

  /// No description provided for @authTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get authTermsOfUse;

  /// No description provided for @authPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicy;

  /// No description provided for @authBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get authBack;

  /// No description provided for @authCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your free account'**
  String get authCreateTitle;

  /// No description provided for @authCreateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save your profile and be ready for Passport stamps and the daily quiz when they launch.'**
  String get authCreateSubtitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authFullNameHint;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authCreatePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get authCreatePasswordHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authPasswordRule;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account…'**
  String get authCreatingAccount;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @authEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get authEmailTaken;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get authSigningIn;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get authNameRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'This password is too long.'**
  String get authPasswordTooLong;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get authPasswordRequired;

  /// No description provided for @authOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please try again.'**
  String get authOffline;

  /// No description provided for @authWelcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBackTitle;

  /// No description provided for @authWelcomeBackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the email and password you signed up with.'**
  String get authWelcomeBackSubtitle;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authWrongCredentials;

  /// No description provided for @authUsesGoogle.
  ///
  /// In en, this message translates to:
  /// **'This account uses Google sign-in.'**
  String get authUsesGoogle;

  /// No description provided for @authNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authNewHere;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authResetTitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you signed up with and we\'ll send you a reset link.'**
  String get authResetSubtitle;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get authSending;

  /// No description provided for @authCheckInbox.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get authCheckInbox;

  /// No description provided for @authResetSentTo.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, we\'ve sent a reset link. Check your inbox and spam folder.'**
  String authResetSentTo(String email);

  /// No description provided for @authResetCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authResetCreateAccount;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authResendLink.
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get authResendLink;

  /// No description provided for @authResendLinkIn.
  ///
  /// In en, this message translates to:
  /// **'Resend link in {time}'**
  String authResendLinkIn(String time);

  /// No description provided for @authLinkResent.
  ///
  /// In en, this message translates to:
  /// **'We sent the link again.'**
  String get authLinkResent;

  /// No description provided for @authWelcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}!'**
  String authWelcomeGreeting(String greeting, String name);

  /// No description provided for @authWelcomeGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}!'**
  String authWelcomeGreetingNoName(String greeting);

  /// No description provided for @authWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Start exploring {city}.'**
  String authWelcomeBody(String city);

  /// No description provided for @authComingForMembers.
  ///
  /// In en, this message translates to:
  /// **'Coming soon for members'**
  String get authComingForMembers;

  /// No description provided for @authStampWelcome.
  ///
  /// In en, this message translates to:
  /// **'WELCOME'**
  String get authStampWelcome;

  /// No description provided for @authStampMember.
  ///
  /// In en, this message translates to:
  /// **'MEMBER'**
  String get authStampMember;

  /// No description provided for @authStartExploring.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get authStartExploring;

  /// No description provided for @authVerifyBanner.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email — check your inbox.'**
  String get authVerifyBanner;

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get authResend;

  /// No description provided for @authVerifySent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Check your inbox.'**
  String get authVerifySent;

  /// No description provided for @authEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified ✓'**
  String get authEmailVerified;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Tap it to confirm your account.'**
  String authVerifyBody(String email);

  /// No description provided for @authOpenEmailApp.
  ///
  /// In en, this message translates to:
  /// **'Open email app'**
  String get authOpenEmailApp;

  /// No description provided for @authIveVerified.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get authIveVerified;

  /// No description provided for @authChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get authChecking;

  /// No description provided for @authNotVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet — check your inbox and spam folder.'**
  String get authNotVerifiedYet;

  /// No description provided for @authResendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get authResendEmail;

  /// No description provided for @authResendEmailIn.
  ///
  /// In en, this message translates to:
  /// **'Resend email in {time}'**
  String authResendEmailIn(String time);

  /// No description provided for @authSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get authSkipForNow;

  /// No description provided for @authDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get authDismiss;

  /// No description provided for @authSignInOrJoin.
  ///
  /// In en, this message translates to:
  /// **'Sign in or join free'**
  String get authSignInOrJoin;

  /// No description provided for @guestEbooksFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Read every e-book for free'**
  String get guestEbooksFreeTitle;

  /// No description provided for @guestReadEbooks.
  ///
  /// In en, this message translates to:
  /// **'Read e-books'**
  String get guestReadEbooks;

  /// No description provided for @eventsThisWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week in {city}'**
  String eventsThisWeekTitle(String city);

  /// No description provided for @eventsAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Free events this week'**
  String get eventsAllTitle;

  /// No description provided for @eventsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get eventsToday;

  /// No description provided for @eventsTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get eventsTomorrow;

  /// No description provided for @eventsAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get eventsAllDay;

  /// No description provided for @eventsFreeEntry.
  ///
  /// In en, this message translates to:
  /// **'Free entry'**
  String get eventsFreeEntry;

  /// No description provided for @eventsEmpty.
  ///
  /// In en, this message translates to:
  /// **'New free events every Thursday'**
  String get eventsEmpty;

  /// No description provided for @eventsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load events. Check your connection and try again.'**
  String get eventsLoadFailed;

  /// No description provided for @eventsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventsRetry;

  /// No description provided for @eventsGuestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 free event this week} other{{count} free events this week}}'**
  String eventsGuestCount(int count);

  /// No description provided for @eventsGuestCountBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in free to see dates, venues and details.'**
  String get eventsGuestCountBody;

  /// No description provided for @eventsGuestNoCount.
  ///
  /// In en, this message translates to:
  /// **'Free events in {city} every week.'**
  String eventsGuestNoCount(String city);

  /// No description provided for @eventsGuestNoCountBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in free to unlock them.'**
  String get eventsGuestNoCountBody;

  /// No description provided for @eventsMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'Free events are for members'**
  String get eventsMembersOnly;

  /// No description provided for @eventsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get eventsShare;

  /// No description provided for @eventsAbout.
  ///
  /// In en, this message translates to:
  /// **'About this event'**
  String get eventsAbout;

  /// No description provided for @eventsAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Get alerts when new free events are posted?'**
  String get eventsAlertsTitle;

  /// No description provided for @eventsAlertsBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you one notification a week when new free events are up. You can turn it off in Settings.'**
  String get eventsAlertsBody;

  /// No description provided for @eventsAlertsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get eventsAlertsAllow;

  /// No description provided for @eventsAlertsNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get eventsAlertsNotNow;

  /// No description provided for @eventsTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get eventsTonight;

  /// No description provided for @eventsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get eventsFree;

  /// No description provided for @eventsPosterCredit.
  ///
  /// In en, this message translates to:
  /// **'Poster: {credit}'**
  String eventsPosterCredit(String credit);

  /// No description provided for @eventsPosterOf.
  ///
  /// In en, this message translates to:
  /// **'Poster for {title}'**
  String eventsPosterOf(String title);

  /// No description provided for @eventsOpenPoster.
  ///
  /// In en, this message translates to:
  /// **'Open poster full screen'**
  String get eventsOpenPoster;

  /// No description provided for @eventsClosePoster.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get eventsClosePoster;

  /// No description provided for @quizPoints.
  ///
  /// In en, this message translates to:
  /// **'+{points} pts'**
  String quizPoints(int points);

  /// No description provided for @quizDayBonus.
  ///
  /// In en, this message translates to:
  /// **'Day {day} bonus +{points}'**
  String quizDayBonus(int day, int points);

  /// No description provided for @quizPlay.
  ///
  /// In en, this message translates to:
  /// **'Play today\'s quiz'**
  String get quizPlay;

  /// No description provided for @quizContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get quizContinue;

  /// No description provided for @quizDone.
  ///
  /// In en, this message translates to:
  /// **'Done for today ✓'**
  String get quizDone;

  /// No description provided for @quizTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow for a new quiz.'**
  String get quizTomorrow;

  /// No description provided for @quizNewWeekTomorrow.
  ///
  /// In en, this message translates to:
  /// **'A new week starts tomorrow at Day 1.'**
  String get quizNewWeekTomorrow;

  /// No description provided for @quizGuestTeaser.
  ///
  /// In en, this message translates to:
  /// **'Play a 3-question {city} quiz every day and earn points. Sign in free to play.'**
  String quizGuestTeaser(String city);

  /// No description provided for @quizLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load today\'s quiz. Check your connection and try again.'**
  String get quizLoadFailed;

  /// No description provided for @quizNotReady.
  ///
  /// In en, this message translates to:
  /// **'Today\'s quiz isn\'t ready yet. Please check back later.'**
  String get quizNotReady;

  /// No description provided for @quizStep.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String quizStep(int number, int total);

  /// No description provided for @quizTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not quite — try again.'**
  String get quizTryAgain;

  /// No description provided for @quizSpotOn.
  ///
  /// In en, this message translates to:
  /// **'Spot on!'**
  String get quizSpotOn;

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get quizNext;

  /// No description provided for @quizSeeResult.
  ///
  /// In en, this message translates to:
  /// **'See result'**
  String get quizSeeResult;

  /// No description provided for @quizBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get quizBackHome;

  /// No description provided for @quizClose.
  ///
  /// In en, this message translates to:
  /// **'Close quiz'**
  String get quizClose;

  /// No description provided for @quizLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the quiz?'**
  String get quizLeaveTitle;

  /// No description provided for @quizLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You can continue later today.'**
  String get quizLeaveBody;

  /// No description provided for @quizLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get quizLeave;

  /// No description provided for @quizKeepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get quizKeepPlaying;

  /// No description provided for @quizFirstTry.
  ///
  /// In en, this message translates to:
  /// **'{score} of {total} on the first try'**
  String quizFirstTry(int score, int total);

  /// No description provided for @quizPointsEarned.
  ///
  /// In en, this message translates to:
  /// **'Points earned'**
  String get quizPointsEarned;

  /// No description provided for @quizPointsBalance.
  ///
  /// In en, this message translates to:
  /// **'Points balance'**
  String get quizPointsBalance;

  /// No description provided for @quizBalanceValue.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String quizBalanceValue(int points);

  /// No description provided for @quizThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get quizThisWeek;

  /// No description provided for @quizNextBonus.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Play 1 more day} other{Play {days} more days}} this week for +{points} at Day {day}'**
  String quizNextBonus(int days, int points, int day);

  /// No description provided for @quizWeekFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this week.'**
  String get quizWeekFailed;

  /// No description provided for @quizWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Wrong answer'**
  String get quizWrongAnswer;

  /// No description provided for @quizCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get quizCorrectAnswer;

  /// No description provided for @quizDayPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get quizDayPlayed;

  /// No description provided for @passportOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Passport'**
  String passportOf(String name);

  /// No description provided for @passportYours.
  ///
  /// In en, this message translates to:
  /// **'Your Passport'**
  String get passportYours;

  /// No description provided for @passportPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String passportPoints(int points);

  /// No description provided for @passportProgress.
  ///
  /// In en, this message translates to:
  /// **'{collected} of {total} {city} Stamps collected'**
  String passportProgress(int collected, int total, String city);

  /// No description provided for @passportPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String passportPercent(int percent);

  /// No description provided for @passportStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get passportStamps;

  /// No description provided for @passportLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get passportLocked;

  /// No description provided for @passportCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get passportCollected;

  /// No description provided for @passportCollectedOn.
  ///
  /// In en, this message translates to:
  /// **'Collected on {date}'**
  String passportCollectedOn(String date);

  /// No description provided for @passportCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get passportCheckIn;

  /// No description provided for @passportOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get passportOpenMaps;

  /// No description provided for @passportGuestBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in free to collect stamps and earn points'**
  String get passportGuestBanner;

  /// No description provided for @passportLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the Passport. Check your connection and try again.'**
  String get passportLoadFailed;

  /// No description provided for @passportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stamps to collect yet. Please check back later.'**
  String get passportEmpty;

  /// No description provided for @passportSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last saved stamps.'**
  String get passportSaved;

  /// No description provided for @passportSavedGuest.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing the last saved places.'**
  String get passportSavedGuest;

  /// No description provided for @passportCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Passport Complete — All {total} {city} Stamps Inked!'**
  String passportCompleteTitle(int total, String city);

  /// No description provided for @passportCompleteBonus.
  ///
  /// In en, this message translates to:
  /// **'All-stamps bonus: +{points} pts'**
  String passportCompleteBonus(int points);

  /// No description provided for @passportGpsNearby.
  ///
  /// In en, this message translates to:
  /// **'GPS Nearby · {distance}'**
  String passportGpsNearby(String distance);

  /// No description provided for @passportNear.
  ///
  /// In en, this message translates to:
  /// **'You\'re near {place}'**
  String passportNear(String place);

  /// No description provided for @passportNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest · {distance}'**
  String passportNearest(String distance);

  /// No description provided for @passportLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding stamps and partners near you…'**
  String get passportLocating;

  /// No description provided for @passportRefreshLocation.
  ///
  /// In en, this message translates to:
  /// **'Update my location'**
  String get passportRefreshLocation;

  /// No description provided for @passportLocationWhy.
  ///
  /// In en, this message translates to:
  /// **'We use your location only while the Passport is open, to find stamps and partners near you and confirm check-ins.'**
  String get passportLocationWhy;

  /// No description provided for @passportLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Find stamps and partners near you'**
  String get passportLocationTitle;

  /// No description provided for @passportUseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get passportUseLocation;

  /// No description provided for @passportLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Without your location we can\'t confirm you\'re at a place, so you can\'t check in yet.'**
  String get passportLocationDenied;

  /// No description provided for @passportLocationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for this app. Allow it in Settings to check in.'**
  String get passportLocationBlocked;

  /// No description provided for @passportOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get passportOpenSettings;

  /// No description provided for @passportLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s location is off. Turn it on to check in.'**
  String get passportLocationOff;

  /// No description provided for @passportTurnOnLocation.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get passportTurnOnLocation;

  /// No description provided for @passportNoFix.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your location. Move to an open area and try again.'**
  String get passportNoFix;

  /// No description provided for @passportTooFar.
  ///
  /// In en, this message translates to:
  /// **'You\'re {distance} away — get within {radius}'**
  String passportTooFar(String distance, String radius);

  /// No description provided for @passportInaccurate.
  ///
  /// In en, this message translates to:
  /// **'Your location isn\'t accurate enough. Move to an open area and try again.'**
  String get passportInaccurate;

  /// No description provided for @passportApproximate.
  ///
  /// In en, this message translates to:
  /// **'The app only has your approximate location. Turn on precise location in Settings to check in.'**
  String get passportApproximate;

  /// No description provided for @passportMock.
  ///
  /// In en, this message translates to:
  /// **'Check-in doesn\'t work with a mock location. Turn off mock location apps and try again.'**
  String get passportMock;

  /// No description provided for @passportRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many check-in attempts. Please wait a few minutes and try again.'**
  String get passportRateLimited;

  /// No description provided for @passportNotFound.
  ///
  /// In en, this message translates to:
  /// **'This place isn\'t available for check-in right now.'**
  String get passportNotFound;

  /// No description provided for @passportAlready.
  ///
  /// In en, this message translates to:
  /// **'You already have this stamp.'**
  String get passportAlready;

  /// No description provided for @passportCheckInFailed.
  ///
  /// In en, this message translates to:
  /// **'Check-in didn\'t work. Please try again.'**
  String get passportCheckInFailed;

  /// No description provided for @passportInked.
  ///
  /// In en, this message translates to:
  /// **'{place} Inked!'**
  String passportInked(String place);

  /// No description provided for @passportEarnedPoints.
  ///
  /// In en, this message translates to:
  /// **'+{points} Passport points'**
  String passportEarnedPoints(int points);

  /// No description provided for @passportEarned.
  ///
  /// In en, this message translates to:
  /// **'You earned {points}.'**
  String passportEarned(String points);

  /// No description provided for @passportCollectedCount.
  ///
  /// In en, this message translates to:
  /// **'{collected} of {total} stamps collected!'**
  String passportCollectedCount(int collected, int total);

  /// No description provided for @passportStamped.
  ///
  /// In en, this message translates to:
  /// **'STAMPED!'**
  String get passportStamped;

  /// No description provided for @passportNewBalance.
  ///
  /// In en, this message translates to:
  /// **'New balance: {points} pts'**
  String passportNewBalance(int points);

  /// No description provided for @passportKeepExploring.
  ///
  /// In en, this message translates to:
  /// **'Keep exploring'**
  String get passportKeepExploring;

  /// No description provided for @settingsLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get settingsLicences;

  /// No description provided for @passportBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get passportBadges;

  /// No description provided for @passportBadgesProgress.
  ///
  /// In en, this message translates to:
  /// **'{collected} of {total} partner badges'**
  String passportBadgesProgress(int collected, int total);

  /// No description provided for @passportBadgesGuestBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in free to earn partner badges'**
  String get passportBadgesGuestBanner;

  /// No description provided for @passportBadgesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No partners yet'**
  String get passportBadgesEmpty;

  /// No description provided for @passportBadgesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the partners. Check your connection and try again.'**
  String get passportBadgesLoadFailed;

  /// No description provided for @passportBadgesSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last saved badges.'**
  String get passportBadgesSaved;

  /// No description provided for @passportBadgesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get passportBadgesAll;

  /// No description provided for @passportKindStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get passportKindStamp;

  /// No description provided for @passportKindPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get passportKindPartner;

  /// No description provided for @passportReadReview.
  ///
  /// In en, this message translates to:
  /// **'Read our review'**
  String get passportReadReview;

  /// No description provided for @passportQrOnly.
  ///
  /// In en, this message translates to:
  /// **'Check-in here needs a QR code, which the app can\'t scan yet.'**
  String get passportQrOnly;

  /// No description provided for @passportAlreadyEarned.
  ///
  /// In en, this message translates to:
  /// **'You already have this badge.'**
  String get passportAlreadyEarned;

  /// No description provided for @passportBadgeEarned.
  ///
  /// In en, this message translates to:
  /// **'Badge earned · +{points} pts'**
  String passportBadgeEarned(int points);

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTitle;

  /// No description provided for @rewardsMyVouchers.
  ///
  /// In en, this message translates to:
  /// **'My vouchers'**
  String get rewardsMyVouchers;

  /// No description provided for @rewardsBalance.
  ///
  /// In en, this message translates to:
  /// **'Points balance'**
  String get rewardsBalance;

  /// No description provided for @rewardsPointsHistory.
  ///
  /// In en, this message translates to:
  /// **'Points history'**
  String get rewardsPointsHistory;

  /// No description provided for @rewardsPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String rewardsPoints(int points);

  /// No description provided for @rewardsRing.
  ///
  /// In en, this message translates to:
  /// **'{balance} / {cost} pts'**
  String rewardsRing(int balance, int cost);

  /// No description provided for @rewardsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to claim!'**
  String get rewardsReady;

  /// No description provided for @rewardsMysteryVoucher.
  ///
  /// In en, this message translates to:
  /// **'Mystery Voucher'**
  String get rewardsMysteryVoucher;

  /// No description provided for @rewardsWorth.
  ///
  /// In en, this message translates to:
  /// **'worth {value}'**
  String rewardsWorth(String value);

  /// No description provided for @rewardsOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left'**
  String rewardsOnlyLeft(int count);

  /// No description provided for @rewardsInside.
  ///
  /// In en, this message translates to:
  /// **'What\'s inside? Find out when you claim it.'**
  String get rewardsInside;

  /// No description provided for @rewardsSmallPrint.
  ///
  /// In en, this message translates to:
  /// **'Limited quantity · Collect at the {appName} office · T&C apply'**
  String rewardsSmallPrint(String appName);

  /// No description provided for @rewardsViewTerms.
  ///
  /// In en, this message translates to:
  /// **'View T&C'**
  String get rewardsViewTerms;

  /// No description provided for @rewardsTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards T&C'**
  String get rewardsTermsTitle;

  /// No description provided for @rewardsTermsMissing.
  ///
  /// In en, this message translates to:
  /// **'The T&C can\'t be shown right now. Please ask our office before you redeem.'**
  String get rewardsTermsMissing;

  /// No description provided for @rewardsGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get rewardsGotIt;

  /// No description provided for @rewardsPointsToGo.
  ///
  /// In en, this message translates to:
  /// **'{points} more pts to go'**
  String rewardsPointsToGo(int points);

  /// No description provided for @rewardsSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get rewardsSoldOut;

  /// No description provided for @rewardsJustSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this voucher has just run out. No points were taken.'**
  String get rewardsJustSoldOut;

  /// No description provided for @rewardsRedeemNow.
  ///
  /// In en, this message translates to:
  /// **'Redeem now'**
  String get rewardsRedeemNow;

  /// No description provided for @rewardsNoItems.
  ///
  /// In en, this message translates to:
  /// **'Vouchers coming soon'**
  String get rewardsNoItems;

  /// No description provided for @rewardsAllClaimed.
  ///
  /// In en, this message translates to:
  /// **'All claimed — more coming soon'**
  String get rewardsAllClaimed;

  /// No description provided for @rewardsChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your {value} voucher'**
  String rewardsChooseTitle(String value);

  /// No description provided for @rewardsChooseTitlePlain.
  ///
  /// In en, this message translates to:
  /// **'Choose your voucher'**
  String get rewardsChooseTitlePlain;

  /// No description provided for @rewardsWillUse.
  ///
  /// In en, this message translates to:
  /// **'{points} pts will be used'**
  String rewardsWillUse(int points);

  /// No description provided for @rewardsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get rewardsChoose;

  /// No description provided for @rewardsConfirmUse.
  ///
  /// In en, this message translates to:
  /// **'Use {points} pts for {voucher} at {partner}?'**
  String rewardsConfirmUse(int points, String voucher, String partner);

  /// No description provided for @rewardsItemsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the vouchers. Check your connection and try again.'**
  String get rewardsItemsFailed;

  /// No description provided for @rewardsUnanswered.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t get an answer for “{voucher}”. It may already be yours: check My vouchers before you choose another one.'**
  String rewardsUnanswered(String voucher);

  /// No description provided for @rewardsSignInToRedeem.
  ///
  /// In en, this message translates to:
  /// **'Sign in to redeem'**
  String get rewardsSignInToRedeem;

  /// No description provided for @rewardsGoOnline.
  ///
  /// In en, this message translates to:
  /// **'Go online to redeem'**
  String get rewardsGoOnline;

  /// No description provided for @rewardsTeaser.
  ///
  /// In en, this message translates to:
  /// **'Mystery reward'**
  String get rewardsTeaser;

  /// No description provided for @rewardsRevealingSoon.
  ///
  /// In en, this message translates to:
  /// **'Revealing soon'**
  String get rewardsRevealingSoon;

  /// No description provided for @rewardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Rewards are coming soon — keep collecting points'**
  String get rewardsEmpty;

  /// No description provided for @rewardsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the rewards. Check your connection and try again.'**
  String get rewardsLoadFailed;

  /// No description provided for @rewardsSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing the last saved rewards.'**
  String get rewardsSaved;

  /// No description provided for @rewardsHowToEarn.
  ///
  /// In en, this message translates to:
  /// **'How to earn points'**
  String get rewardsHowToEarn;

  /// No description provided for @rewardsEarnQuiz.
  ///
  /// In en, this message translates to:
  /// **'Daily quiz'**
  String get rewardsEarnQuiz;

  /// No description provided for @rewardsEarnStamps.
  ///
  /// In en, this message translates to:
  /// **'{city} stamps'**
  String rewardsEarnStamps(String city);

  /// No description provided for @rewardsEarnBadges.
  ///
  /// In en, this message translates to:
  /// **'Partner badges'**
  String get rewardsEarnBadges;

  /// No description provided for @rewardsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Redeem {title} for {points} pts?'**
  String rewardsConfirmTitle(String title, int points);

  /// No description provided for @rewardsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll collect it at our office.'**
  String get rewardsConfirmBody;

  /// No description provided for @rewardsAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the T&C'**
  String get rewardsAgree;

  /// No description provided for @rewardsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get rewardsCancel;

  /// No description provided for @rewardsRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get rewardsRedeem;

  /// No description provided for @rewardsNotEnough.
  ///
  /// In en, this message translates to:
  /// **'You need {points} more pts to redeem this.'**
  String rewardsNotEnough(int points);

  /// No description provided for @rewardsNotEnoughPlain.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough points for this voucher.'**
  String get rewardsNotEnoughPlain;

  /// No description provided for @rewardsTermsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the T&C first.'**
  String get rewardsTermsNeeded;

  /// No description provided for @rewardsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This voucher isn\'t available any more.'**
  String get rewardsUnavailable;

  /// No description provided for @rewardsNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t get an answer. Check your connection and try again — you won\'t be charged twice.'**
  String get rewardsNoAnswer;

  /// No description provided for @rewardsRedeemFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Please try again.'**
  String get rewardsRedeemFailed;

  /// No description provided for @rewardsReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get rewardsReplay;

  /// No description provided for @rewardsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip animation'**
  String get rewardsSkip;

  /// No description provided for @rewardsYourVoucher.
  ///
  /// In en, this message translates to:
  /// **'Your voucher'**
  String get rewardsYourVoucher;

  /// No description provided for @rewardsRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Voucher redeemed'**
  String get rewardsRedeemed;

  /// No description provided for @rewardsReserved.
  ///
  /// In en, this message translates to:
  /// **'Your voucher is reserved!'**
  String get rewardsReserved;

  /// No description provided for @rewardsSpent.
  ///
  /// In en, this message translates to:
  /// **'−{points} pts'**
  String rewardsSpent(int points);

  /// No description provided for @rewardsSpentBalance.
  ///
  /// In en, this message translates to:
  /// **'−{points} pts · New balance {balance} pts'**
  String rewardsSpentBalance(int points, int balance);

  /// No description provided for @rewardsHowToUse.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get rewardsHowToUse;

  /// No description provided for @rewardsPartnerUntil.
  ///
  /// In en, this message translates to:
  /// **'Use at the partner until {date}'**
  String rewardsPartnerUntil(String date);

  /// No description provided for @rewardsCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect it at our office'**
  String get rewardsCollectTitle;

  /// No description provided for @rewardsClaimCode.
  ///
  /// In en, this message translates to:
  /// **'Claim code'**
  String get rewardsClaimCode;

  /// No description provided for @rewardsCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy claim code'**
  String get rewardsCopyCode;

  /// No description provided for @rewardsCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Claim code copied'**
  String get rewardsCodeCopied;

  /// No description provided for @rewardsCollectBy.
  ///
  /// In en, this message translates to:
  /// **'Collect at our office by {date}'**
  String rewardsCollectBy(String date);

  /// No description provided for @rewardsCollectByShort.
  ///
  /// In en, this message translates to:
  /// **'Collect by {date}'**
  String rewardsCollectByShort(String date);

  /// No description provided for @rewardsBringId.
  ///
  /// In en, this message translates to:
  /// **'Bring this claim code and your IC/passport.'**
  String get rewardsBringId;

  /// No description provided for @rewardsCallUs.
  ///
  /// In en, this message translates to:
  /// **'Call us'**
  String get rewardsCallUs;

  /// No description provided for @rewardsOfficeMissing.
  ///
  /// In en, this message translates to:
  /// **'The office details can\'t be shown right now.'**
  String get rewardsOfficeMissing;

  /// No description provided for @rewardsViewVouchers.
  ///
  /// In en, this message translates to:
  /// **'View in My vouchers'**
  String get rewardsViewVouchers;

  /// No description provided for @rewardsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get rewardsDone;

  /// No description provided for @rewardsOfficeDetails.
  ///
  /// In en, this message translates to:
  /// **'Office details'**
  String get rewardsOfficeDetails;

  /// No description provided for @rewardsStatusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get rewardsStatusReserved;

  /// No description provided for @rewardsStatusCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get rewardsStatusCollected;

  /// No description provided for @rewardsStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get rewardsStatusExpired;

  /// No description provided for @rewardsStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get rewardsStatusCancelled;

  /// No description provided for @rewardsCollectedOn.
  ///
  /// In en, this message translates to:
  /// **'Collected {date}'**
  String rewardsCollectedOn(String date);

  /// No description provided for @rewardsNotCollected.
  ///
  /// In en, this message translates to:
  /// **'Not collected by {date}'**
  String rewardsNotCollected(String date);

  /// No description provided for @rewardsCancelledRefunded.
  ///
  /// In en, this message translates to:
  /// **'Cancelled — points refunded'**
  String get rewardsCancelledRefunded;

  /// No description provided for @rewardsVouchersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vouchers yet. Redeem your points for a reward and it will show here.'**
  String get rewardsVouchersEmpty;

  /// No description provided for @rewardsVouchersFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your vouchers. Check your connection and try again.'**
  String get rewardsVouchersFailed;

  /// No description provided for @rewardsVouchersSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last saved vouchers.'**
  String get rewardsVouchersSaved;

  /// No description provided for @rewardsHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No points yet. Play the daily quiz or check in to earn some.'**
  String get rewardsHistoryEmpty;

  /// No description provided for @rewardsHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your points history. Check your connection and try again.'**
  String get rewardsHistoryFailed;

  /// No description provided for @rewardsHistorySaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last saved points history.'**
  String get rewardsHistorySaved;

  /// No description provided for @rewardsHistoryMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get rewardsHistoryMore;

  /// No description provided for @rewardsSourceQuiz.
  ///
  /// In en, this message translates to:
  /// **'Daily quiz'**
  String get rewardsSourceQuiz;

  /// No description provided for @rewardsSourceQuizBonus.
  ///
  /// In en, this message translates to:
  /// **'Quiz streak bonus'**
  String get rewardsSourceQuizBonus;

  /// No description provided for @rewardsSourceStamp.
  ///
  /// In en, this message translates to:
  /// **'{city} stamp'**
  String rewardsSourceStamp(String city);

  /// No description provided for @rewardsSourceStampBonus.
  ///
  /// In en, this message translates to:
  /// **'All-stamps bonus'**
  String get rewardsSourceStampBonus;

  /// No description provided for @rewardsSourceBadge.
  ///
  /// In en, this message translates to:
  /// **'Partner badge'**
  String get rewardsSourceBadge;

  /// No description provided for @rewardsSourceRedeem.
  ///
  /// In en, this message translates to:
  /// **'Reward redeemed'**
  String get rewardsSourceRedeem;

  /// No description provided for @rewardsSourceRefund.
  ///
  /// In en, this message translates to:
  /// **'Reward refund'**
  String get rewardsSourceRefund;

  /// No description provided for @rewardsSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get rewardsSourceOther;

  /// No description provided for @cityHighlights.
  ///
  /// In en, this message translates to:
  /// **'{city} Highlights'**
  String cityHighlights(String city);

  /// No description provided for @cityExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore {city}'**
  String cityExplore(String city);

  /// No description provided for @cityBeyond.
  ///
  /// In en, this message translates to:
  /// **'Beyond {city}'**
  String cityBeyond(String city);

  /// No description provided for @cityGlance.
  ///
  /// In en, this message translates to:
  /// **'{city} @ A Glance'**
  String cityGlance(String city);

  /// No description provided for @cityGettingAround.
  ///
  /// In en, this message translates to:
  /// **'Getting Around {city}'**
  String cityGettingAround(String city);

  /// No description provided for @cityKids.
  ///
  /// In en, this message translates to:
  /// **'{city} 4 Kids'**
  String cityKids(String city);

  /// No description provided for @cityArtScene.
  ///
  /// In en, this message translates to:
  /// **'{city} Art Scene'**
  String cityArtScene(String city);

  /// No description provided for @guestSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search {cityFull}'**
  String guestSearchLabel(String cityFull);

  /// No description provided for @guestDailyQuiz.
  ///
  /// In en, this message translates to:
  /// **'Daily {city} Quiz'**
  String guestDailyQuiz(String city);

  /// No description provided for @guestEbooksLabel.
  ///
  /// In en, this message translates to:
  /// **'{appName} E-Books'**
  String guestEbooksLabel(String appName);

  /// No description provided for @tripTitle.
  ///
  /// In en, this message translates to:
  /// **'My {city} Trip'**
  String tripTitle(String city);

  /// No description provided for @tripReminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for {appName}'**
  String tripReminderDenied(String appName);

  /// No description provided for @tripShareHeading.
  ///
  /// In en, this message translates to:
  /// **'My Trip — {appName}'**
  String tripShareHeading(String appName);

  /// No description provided for @profileMemberFallback.
  ///
  /// In en, this message translates to:
  /// **'{program} member'**
  String profileMemberFallback(String program);

  /// No description provided for @profileNewsletter.
  ///
  /// In en, this message translates to:
  /// **'Send me monthly {city} updates'**
  String profileNewsletter(String city);

  /// No description provided for @careerOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Career Opportunity'**
  String get careerOpportunity;

  /// No description provided for @contest.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get contest;

  /// No description provided for @ourCompanyDescription.
  ///
  /// In en, this message translates to:
  /// **'{appName} is a quarterly guidebook, first published in August 2007. We are a free travel guidebook that helps travellers make their travel plans around Malaysia\'s capital city, {cityFull}. {appName} includes travel tips, places to explore, kid-friendly locations, hotels, and more. With {appName}, navigating the city becomes easier.'**
  String ourCompanyDescription(String appName, String cityFull);

  /// No description provided for @glanceBody1.
  ///
  /// In en, this message translates to:
  /// **'{cityFull} city centre ({city}) is renowned for its tall, futuristic skyscrapers and modern structures. Yet, to experience {city}, you are going to have to walk through its streets and roads to appreciate {city} at its best. That\'s how you\'re going to be able to smell the food from the hawker stalls, appreciate the murals on some of the older buildings. The more you walk, the more you will come to realise that {city} is not just about concrete skyscrapers, but is a work of architectural art. Sauntering along the streets, you would be able to take in the sights of {city} better.'**
  String glanceBody1(String cityFull, String city);

  /// No description provided for @glanceBody2.
  ///
  /// In en, this message translates to:
  /// **'{city}\'s establishment was almost an accident. In 1857, 87 Chinese prospectors, looking for tin, arrived at the meeting point of the Klang and Gombak rivers and set up camp, naming the place {cityFull}, meaning \'muddy confluence\'.'**
  String glanceBody2(String cityFull, String city);

  /// No description provided for @lrtDescription.
  ///
  /// In en, this message translates to:
  /// **'The Light Rail Transit (LRT) is one of the most commonly used public rail transport. The LRT is divided into two lines: Ampang/Sri Petaling and Kelana Jaya. This is the best means of transport if you are thinking of visiting places that aren’t within walking distance of {cityFull} city centre. Helpline: 03-7885 2585'**
  String lrtDescription(String cityFull);

  /// No description provided for @klMonorailDescription.
  ///
  /// In en, this message translates to:
  /// **'The KL Monorail is a simple yet well-connected train system which runs between {cityFull}’s transport hub KL Sentral and Titiwangsa in the heart of the city. It acts as a bridge between {cityFull} city centre and the inner areas of the city. The KL Monorail starts operations at 6.00 am and ceases at 12.00 am. Helpline: 03-2267 9888'**
  String klMonorailDescription(String cityFull);

  /// No description provided for @weatherDescription.
  ///
  /// In en, this message translates to:
  /// **'The climate in {city} is quite humid all year-round. Anyone travelling to {city} must always be ready for rains at any time of the year. Regardless, the best time to visit {city} is from May-July or December-February. The weather can be pretty hot between March - April. Due to the forest fires from Sumatera which typically happens between June - August, the dust particles may cast a haze over {city} thus making it not an ideal time to visit the city.'**
  String weatherDescription(String city);

  /// No description provided for @aboutRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'All Rights Reserved'**
  String get aboutRightsReserved;

  /// No description provided for @contactIntro.
  ///
  /// In en, this message translates to:
  /// **'We\'re here to help you'**
  String get contactIntro;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @bookmarkAdded.
  ///
  /// In en, this message translates to:
  /// **'Bookmark added'**
  String get bookmarkAdded;

  /// No description provided for @bookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get bookmarkRemoved;

  /// No description provided for @articleReadMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String articleReadMinutes(int minutes);

  /// No description provided for @articleBy.
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String articleBy(String author);

  /// No description provided for @articleOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get articleOpenInBrowser;

  /// No description provided for @articleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No content available.'**
  String get articleEmpty;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on a place or blog post to save it here.'**
  String get savedEmptyBody;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get tabPassport;

  /// No description provided for @tabMaps.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get tabMaps;

  /// No description provided for @tabEbook.
  ///
  /// In en, this message translates to:
  /// **'E-Book'**
  String get tabEbook;

  /// No description provided for @mapsLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services to find your position.'**
  String get mapsLocationOff;

  /// No description provided for @mapsLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required to show your position.'**
  String get mapsLocationDenied;

  /// No description provided for @mapsFindingLocation.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get mapsFindingLocation;

  /// No description provided for @mapsLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not determine your location. Try again.'**
  String get mapsLocationFailed;

  /// No description provided for @mapsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find landmarks around {cityFull}'**
  String mapsSubtitle(String cityFull);

  /// No description provided for @mapsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search landmarks'**
  String get mapsSearchHint;

  /// No description provided for @mapsNoLandmarks.
  ///
  /// In en, this message translates to:
  /// **'No landmarks found'**
  String get mapsNoLandmarks;

  /// No description provided for @mapsZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get mapsZoomIn;

  /// No description provided for @mapsZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get mapsZoomOut;

  /// No description provided for @mapsMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapsMyLocation;

  /// No description provided for @mapsNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get mapsNearby;

  /// No description provided for @mapsResetView.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get mapsResetView;

  /// No description provided for @mapsSelectedLandmark.
  ///
  /// In en, this message translates to:
  /// **'Selected landmark'**
  String get mapsSelectedLandmark;

  /// No description provided for @mapsViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get mapsViewDetails;

  /// No description provided for @mapsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Maps.'**
  String get mapsOpenFailed;

  /// No description provided for @landmarkTowers.
  ///
  /// In en, this message translates to:
  /// **'Towers'**
  String get landmarkTowers;

  /// No description provided for @landmarkMosques.
  ///
  /// In en, this message translates to:
  /// **'Mosques'**
  String get landmarkMosques;

  /// No description provided for @landmarkHinduTemples.
  ///
  /// In en, this message translates to:
  /// **'Hindu temples'**
  String get landmarkHinduTemples;

  /// No description provided for @landmarkChineseTemples.
  ///
  /// In en, this message translates to:
  /// **'Chinese temples'**
  String get landmarkChineseTemples;

  /// No description provided for @landmarkMarkets.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get landmarkMarkets;

  /// No description provided for @landmarkFoodStreets.
  ///
  /// In en, this message translates to:
  /// **'Food streets'**
  String get landmarkFoodStreets;

  /// No description provided for @landmarkNeighbourhoods.
  ///
  /// In en, this message translates to:
  /// **'Neighbourhoods'**
  String get landmarkNeighbourhoods;

  /// No description provided for @landmarkTransit.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get landmarkTransit;

  /// No description provided for @landmarkBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get landmarkBusiness;

  /// No description provided for @landmarkStadiums.
  ///
  /// In en, this message translates to:
  /// **'Stadiums'**
  String get landmarkStadiums;

  /// No description provided for @landmarkConcertHalls.
  ///
  /// In en, this message translates to:
  /// **'Concert halls'**
  String get landmarkConcertHalls;

  /// No description provided for @landmarkHistoric.
  ///
  /// In en, this message translates to:
  /// **'Historic'**
  String get landmarkHistoric;

  /// No description provided for @categoryShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get categoryShop;

  /// No description provided for @categorySpa.
  ///
  /// In en, this message translates to:
  /// **'Spa'**
  String get categorySpa;

  /// No description provided for @categoryStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get categoryStay;

  /// No description provided for @categoryLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get categoryLandmark;

  /// No description provided for @categoryEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get categoryEvent;

  /// No description provided for @categoryActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get categoryActivity;

  /// No description provided for @categoryAttraction.
  ///
  /// In en, this message translates to:
  /// **'Attraction'**
  String get categoryAttraction;

  /// No description provided for @categoryCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get categoryCafe;

  /// No description provided for @categoryFestival.
  ///
  /// In en, this message translates to:
  /// **'Festival'**
  String get categoryFestival;

  /// No description provided for @categoryGettingAround.
  ///
  /// In en, this message translates to:
  /// **'Getting Around'**
  String get categoryGettingAround;

  /// No description provided for @categoryHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get categoryHotel;

  /// No description provided for @categoryLandmarks.
  ///
  /// In en, this message translates to:
  /// **'Landmarks'**
  String get categoryLandmarks;

  /// No description provided for @categoryLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get categoryLanguage;

  /// No description provided for @categoryMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get categoryMarket;

  /// No description provided for @categoryMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get categoryMusic;

  /// No description provided for @categoryRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get categoryRestaurant;

  /// No description provided for @categorySports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get categorySports;

  /// No description provided for @categoryWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get categoryWorkshop;

  /// No description provided for @categoryCityHeritage.
  ///
  /// In en, this message translates to:
  /// **'{city} Heritage'**
  String categoryCityHeritage(String city);

  /// No description provided for @distanceMetres.
  ///
  /// In en, this message translates to:
  /// **'{metres} m'**
  String distanceMetres(int metres);

  /// No description provided for @distanceKilometres.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKilometres(String km);

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search, or try \"{example}\"'**
  String searchHint(String example);

  /// No description provided for @searchNearSpa.
  ///
  /// In en, this message translates to:
  /// **'spa near me'**
  String get searchNearSpa;

  /// No description provided for @searchNearFood.
  ///
  /// In en, this message translates to:
  /// **'food near me'**
  String get searchNearFood;

  /// No description provided for @searchNearShop.
  ///
  /// In en, this message translates to:
  /// **'shop near me'**
  String get searchNearShop;

  /// No description provided for @searchNearHotel.
  ///
  /// In en, this message translates to:
  /// **'hotel near me'**
  String get searchNearHotel;

  /// No description provided for @searchNearThingsToDo.
  ///
  /// In en, this message translates to:
  /// **'things to do near me'**
  String get searchNearThingsToDo;

  /// No description provided for @searchNearbyNone.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any places near you.'**
  String get searchNearbyNone;

  /// No description provided for @searchNearbyFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load nearby places right now.'**
  String get searchNearbyFailed;

  /// No description provided for @searchShowingInstead.
  ///
  /// In en, this message translates to:
  /// **'Showing results for \"{keyword}\" instead.'**
  String searchShowingInstead(String keyword);

  /// No description provided for @searchNearbyFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding places near you…'**
  String get searchNearbyFinding;

  /// No description provided for @searchLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load search results. Check your connection and try again.'**
  String get searchLoadFailed;

  /// No description provided for @searchResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchResultCount(int count);

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\".'**
  String searchNoResults(String query);

  /// No description provided for @searchFindNearby.
  ///
  /// In en, this message translates to:
  /// **'Find places near you'**
  String get searchFindNearby;

  /// No description provided for @searchFindCategoryNearby.
  ///
  /// In en, this message translates to:
  /// **'Find {category} near you'**
  String searchFindCategoryNearby(String category);

  /// No description provided for @searchNearMe.
  ///
  /// In en, this message translates to:
  /// **'Search near me'**
  String get searchNearMe;

  /// No description provided for @searchNearestInstead.
  ///
  /// In en, this message translates to:
  /// **'No places within {km} km. Showing the nearest ones.'**
  String searchNearestInstead(String km);

  /// No description provided for @searchNearbyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place near you} other{{count} places near you}}'**
  String searchNearbyCount(int count);

  /// No description provided for @searchNearbyCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {category} near you'**
  String searchNearbyCategoryCount(int count, String category);

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchNearMeHeading.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get searchNearMeHeading;

  /// No description provided for @searchIntro.
  ///
  /// In en, this message translates to:
  /// **'Search shops, stays, spas, medical tourism, and Beyond {city} by name.'**
  String searchIntro(String city);

  /// No description provided for @searchPlaceSemantics.
  ///
  /// In en, this message translates to:
  /// **'{place}, {distance} away. Opens in Google Maps'**
  String searchPlaceSemantics(String place, String distance);

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. Turn on GPS to see places near you.'**
  String get locationOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied, so we can\'t show places near you.'**
  String get locationDenied;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location access is blocked. Enable it in your phone\'s Settings to search near you.'**
  String get locationBlocked;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get your location. Please try again.'**
  String get locationFailed;

  /// No description provided for @buddyName.
  ///
  /// In en, this message translates to:
  /// **'Travel Buddy'**
  String get buddyName;

  /// No description provided for @buddyTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel Buddy AI'**
  String get buddyTitle;

  /// No description provided for @buddySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about {city}'**
  String buddySubtitle(String city);

  /// No description provided for @buddyTagline.
  ///
  /// In en, this message translates to:
  /// **'Always here to help! 😊'**
  String get buddyTagline;

  /// No description provided for @buddyInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about food, places, or activities…'**
  String get buddyInputHint;

  /// No description provided for @buddyGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi there! 👋 I\'m Travel Buddy, your friendly travel guide! Ask me about {city}\'s amazing food and exciting sights, or let me help you plan your perfect day!'**
  String buddyGreeting(String city);

  /// No description provided for @buddyReplyAttractions.
  ///
  /// In en, this message translates to:
  /// **'Top attractions'**
  String get buddyReplyAttractions;

  /// No description provided for @buddyReplyFood.
  ///
  /// In en, this message translates to:
  /// **'Best food'**
  String get buddyReplyFood;

  /// No description provided for @buddyReplyTransport.
  ///
  /// In en, this message translates to:
  /// **'Getting around'**
  String get buddyReplyTransport;

  /// No description provided for @buddyReplyItinerary.
  ///
  /// In en, this message translates to:
  /// **'Plan 2-day {city} itinerary'**
  String buddyReplyItinerary(String city);

  /// No description provided for @buddyReplySupper.
  ///
  /// In en, this message translates to:
  /// **'Best halal supper spots'**
  String get buddyReplySupper;

  /// No description provided for @buddyHello.
  ///
  /// In en, this message translates to:
  /// **'Hi there!'**
  String get buddyHello;

  /// No description provided for @buddyHelloName.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}!'**
  String buddyHelloName(String name);

  /// No description provided for @buddyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Looking for dinner near Bukit Bintang tonight, or planning a half-day trip to Batu Caves?'**
  String get buddyPrompt;

  /// No description provided for @buddyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Travel Buddy'**
  String get buddyOpen;

  /// No description provided for @buddyClose.
  ///
  /// In en, this message translates to:
  /// **'Close Travel Buddy'**
  String get buddyClose;

  /// No description provided for @buddyOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get buddyOpenChat;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateTitle;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Update later'**
  String get updateLater;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @newVouchersTitle.
  ///
  /// In en, this message translates to:
  /// **'New vouchers available!'**
  String get newVouchersTitle;

  /// No description provided for @newVouchersBody.
  ///
  /// In en, this message translates to:
  /// **'New vouchers have been added. Check them out!'**
  String get newVouchersBody;

  /// No description provided for @newVouchersView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get newVouchersView;

  /// No description provided for @scrollToTop.
  ///
  /// In en, this message translates to:
  /// **'Scroll to top'**
  String get scrollToTop;

  /// No description provided for @homeBanner.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get homeBanner;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeWeather.
  ///
  /// In en, this message translates to:
  /// **'{cityFull} weather: {temperature}, {conditions}'**
  String homeWeather(String cityFull, String temperature, String conditions);

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Nasi Lemak, Batu Caves, events…'**
  String get homeSearchHint;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearch;

  /// No description provided for @homeLatestEbook.
  ///
  /// In en, this message translates to:
  /// **'Latest e-book'**
  String get homeLatestEbook;

  /// No description provided for @homeEbookFree.
  ///
  /// In en, this message translates to:
  /// **'Free to read in the app'**
  String get homeEbookFree;

  /// No description provided for @homeBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get homeBrowse;

  /// No description provided for @homeSuggestedPlans.
  ///
  /// In en, this message translates to:
  /// **'Suggested plans'**
  String get homeSuggestedPlans;

  /// No description provided for @homeHighlightsBody.
  ///
  /// In en, this message translates to:
  /// **'Immerse yourself in the best of {cityFull} with our curated highlights. Start planning your trip today!'**
  String homeHighlightsBody(String cityFull);

  /// No description provided for @homeInsiderPicks.
  ///
  /// In en, this message translates to:
  /// **'Insider picks'**
  String get homeInsiderPicks;

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get weatherClear;

  /// No description provided for @weatherMostlyClear.
  ///
  /// In en, this message translates to:
  /// **'Mostly clear'**
  String get weatherMostlyClear;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherOvercast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get weatherOvercast;

  /// No description provided for @weatherFoggy.
  ///
  /// In en, this message translates to:
  /// **'Foggy'**
  String get weatherFoggy;

  /// No description provided for @weatherDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get weatherDrizzle;

  /// No description provided for @weatherRainy.
  ///
  /// In en, this message translates to:
  /// **'Rainy'**
  String get weatherRainy;

  /// No description provided for @weatherSnowy.
  ///
  /// In en, this message translates to:
  /// **'Snowy'**
  String get weatherSnowy;

  /// No description provided for @weatherShowers.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get weatherShowers;

  /// No description provided for @weatherThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get weatherThunderstorm;

  /// No description provided for @passportCardOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get passportCardOpen;

  /// No description provided for @passportCardGuest.
  ///
  /// In en, this message translates to:
  /// **'Collect stamps and points as you explore {cityFull}. Create a free account to start your passport.'**
  String passportCardGuest(String cityFull);

  /// No description provided for @passportCardSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up free'**
  String get passportCardSignUp;

  /// No description provided for @pdfUnavailable.
  ///
  /// In en, this message translates to:
  /// **'PDF not available'**
  String get pdfUnavailable;

  /// No description provided for @pdfLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading PDF…'**
  String get pdfLoading;

  /// No description provided for @pdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Error loading PDF'**
  String get pdfFailed;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String timeDaysAgo(int days);

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, unread'**
  String get notificationsUnread;

  /// No description provided for @notificationsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notificationsClear;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up — no notifications yet.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsNoTitle.
  ///
  /// In en, this message translates to:
  /// **'(No title)'**
  String get notificationsNoTitle;

  /// No description provided for @voucherSpecial.
  ///
  /// In en, this message translates to:
  /// **'SPECIAL'**
  String get voucherSpecial;

  /// No description provided for @voucherExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String voucherExpires(String date);

  /// No description provided for @voucherClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim voucher'**
  String get voucherClaim;

  /// No description provided for @voucherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exclusive deals and discounts for you'**
  String get voucherSubtitle;

  /// No description provided for @voucherLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading vouchers…'**
  String get voucherLoading;

  /// No description provided for @voucherLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load vouchers. Check your connection and try again.'**
  String get voucherLoadFailed;

  /// No description provided for @emptyDefault.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get emptyDefault;

  /// No description provided for @contentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load content. Check your connection and try again.'**
  String get contentLoadFailed;

  /// No description provided for @contentSaved.
  ///
  /// In en, this message translates to:
  /// **'Showing saved content — you\'re offline'**
  String get contentSaved;

  /// No description provided for @contentEnd.
  ///
  /// In en, this message translates to:
  /// **'End of content'**
  String get contentEnd;

  /// No description provided for @contentEndMark.
  ///
  /// In en, this message translates to:
  /// **'-END-'**
  String get contentEndMark;

  /// No description provided for @placeAddToTripShort.
  ///
  /// In en, this message translates to:
  /// **'Add to trip'**
  String get placeAddToTripShort;

  /// No description provided for @placeShare.
  ///
  /// In en, this message translates to:
  /// **'Share this place'**
  String get placeShare;

  /// No description provided for @tripDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String tripDay(int day);

  /// No description provided for @printPopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Prefer the physical copy?'**
  String get printPopupTitle;

  /// No description provided for @printPopupBody.
  ///
  /// In en, this message translates to:
  /// **'Get the printed guide delivered to you.'**
  String get printPopupBody;

  /// No description provided for @printPopupBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get printPopupBuy;

  /// No description provided for @eventsChannel.
  ///
  /// In en, this message translates to:
  /// **'Free events'**
  String get eventsChannel;

  /// No description provided for @eventsChannelBody.
  ///
  /// In en, this message translates to:
  /// **'New free events each week'**
  String get eventsChannelBody;

  /// No description provided for @eventsPushTitle.
  ///
  /// In en, this message translates to:
  /// **'New free events in {city}'**
  String eventsPushTitle(String city);

  /// No description provided for @eventsPushBody.
  ///
  /// In en, this message translates to:
  /// **'See what\'s on this week.'**
  String get eventsPushBody;

  /// No description provided for @callUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Calling isn\'t available on this device. Number copied: {number}'**
  String callUnavailable(String number);

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem (error {code}). Please try again.'**
  String errorServer(int code);

  /// No description provided for @errorSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Please sign in first.'**
  String get errorSignInFirst;

  /// No description provided for @errorSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{provider} sign-in isn\'t available on this device.'**
  String errorSignInUnavailable(String provider);

  /// No description provided for @errorSignInProvider.
  ///
  /// In en, this message translates to:
  /// **'{provider} sign-in failed. Please try again.'**
  String errorSignInProvider(String provider);

  /// No description provided for @ebookTitle.
  ///
  /// In en, this message translates to:
  /// **'E-Books'**
  String get ebookTitle;

  /// No description provided for @ebookReadFree.
  ///
  /// In en, this message translates to:
  /// **'Read free'**
  String get ebookReadFree;

  /// No description provided for @ebookBuyPrint.
  ///
  /// In en, this message translates to:
  /// **'Buy print'**
  String get ebookBuyPrint;

  /// No description provided for @ebookReadNow.
  ///
  /// In en, this message translates to:
  /// **'Read now'**
  String get ebookReadNow;

  /// No description provided for @ebookLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the e-books. Check your connection and try again.'**
  String get ebookLoadFailed;

  /// No description provided for @ebookOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this book. Please try again.'**
  String get ebookOpenFailed;

  /// No description provided for @ebookNoEdition.
  ///
  /// In en, this message translates to:
  /// **'This book has no e-book edition.'**
  String get ebookNoEdition;

  /// No description provided for @ebookDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download this book (error {code}).'**
  String ebookDownloadFailed(int code);

  /// No description provided for @ebookPartFailed.
  ///
  /// In en, this message translates to:
  /// **'Part of this book could not be downloaded.'**
  String get ebookPartFailed;

  /// No description provided for @ebookUpgradeFailed.
  ///
  /// In en, this message translates to:
  /// **'Signed in, but the full book could not load: {reason}'**
  String ebookUpgradeFailed(String reason);

  /// No description provided for @ebookKeepReading.
  ///
  /// In en, this message translates to:
  /// **'Keep reading for free'**
  String get ebookKeepReading;

  /// No description provided for @ebookSignInToRead.
  ///
  /// In en, this message translates to:
  /// **'Sign in to read the whole book'**
  String get ebookSignInToRead;

  /// No description provided for @ebookNoneToRead.
  ///
  /// In en, this message translates to:
  /// **'No e-books to read yet. Please check back soon.'**
  String get ebookNoneToRead;

  /// No description provided for @ebookGuestPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview the first {pages} pages of any book. Sign in free to read them all.'**
  String ebookGuestPreview(int pages);

  /// No description provided for @ebookCoverOf.
  ///
  /// In en, this message translates to:
  /// **'{title} cover'**
  String ebookCoverOf(String title);

  /// No description provided for @ebookLatestEdition.
  ///
  /// In en, this message translates to:
  /// **'Latest edition'**
  String get ebookLatestEdition;

  /// No description provided for @ebookShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String ebookShowAll(int count);

  /// No description provided for @ebookReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Read {title}'**
  String ebookReadTitle(String title);

  /// No description provided for @ebookBack.
  ///
  /// In en, this message translates to:
  /// **'Back to E-Books'**
  String get ebookBack;

  /// No description provided for @ebookPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String ebookPage(String page);

  /// No description provided for @ebookSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving for offline reading, {percent}%'**
  String ebookSaving(int percent);

  /// No description provided for @ebookPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get ebookPrevious;

  /// No description provided for @ebookNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get ebookNext;

  /// No description provided for @ebookLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading {percent}%'**
  String ebookLoading(int percent);

  /// No description provided for @ebookUnlocking.
  ///
  /// In en, this message translates to:
  /// **'Unlocking the full book…'**
  String get ebookUnlocking;

  /// No description provided for @printDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivered in Malaysia. Price depends on your delivery region.'**
  String get printDelivery;

  /// No description provided for @printNone.
  ///
  /// In en, this message translates to:
  /// **'No print books available right now.'**
  String get printNone;

  /// No description provided for @printStockLimit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The only copy in stock is already in your basket.} other{All {count} copies in stock are already in your basket.}}'**
  String printStockLimit(int count);

  /// No description provided for @printSoldOutTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} is sold out.'**
  String printSoldOutTitle(String title);

  /// No description provided for @printCannotOrder.
  ///
  /// In en, this message translates to:
  /// **'This book can\'t be ordered in the app yet.'**
  String get printCannotOrder;

  /// No description provided for @printSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get printSoldOut;

  /// No description provided for @printLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get printLatest;

  /// No description provided for @printCoverOf.
  ///
  /// In en, this message translates to:
  /// **'{title} print edition'**
  String printCoverOf(String title);

  /// No description provided for @printFrom.
  ///
  /// In en, this message translates to:
  /// **'from {price}'**
  String printFrom(String price);

  /// No description provided for @printAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get printAdded;

  /// No description provided for @printAddToBasket.
  ///
  /// In en, this message translates to:
  /// **'Add to basket'**
  String get printAddToBasket;

  /// No description provided for @printInStock.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 in stock} other{{count} in stock}}'**
  String printInStock(int count);

  /// No description provided for @printShipping.
  ///
  /// In en, this message translates to:
  /// **'Included shipping'**
  String get printShipping;

  /// No description provided for @printShippingDvd.
  ///
  /// In en, this message translates to:
  /// **'Included shipping + free DVD'**
  String get printShippingDvd;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Book shop'**
  String get shopTitle;

  /// No description provided for @shopLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load books.'**
  String get shopLoadFailed;

  /// No description provided for @regionPeninsular.
  ///
  /// In en, this message translates to:
  /// **'Peninsular'**
  String get regionPeninsular;

  /// No description provided for @regionEast.
  ///
  /// In en, this message translates to:
  /// **'East Malaysia'**
  String get regionEast;

  /// No description provided for @basketTitle.
  ///
  /// In en, this message translates to:
  /// **'Basket'**
  String get basketTitle;

  /// No description provided for @basketOpen.
  ///
  /// In en, this message translates to:
  /// **'Open print basket'**
  String get basketOpen;

  /// No description provided for @basketItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String basketItems(int count);

  /// No description provided for @basketDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivered in Malaysia. Final shipping is calculated by region at checkout.'**
  String get basketDelivery;

  /// No description provided for @basketSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get basketSubtotal;

  /// No description provided for @basketCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get basketCheckout;

  /// No description provided for @basketContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get basketContinue;

  /// No description provided for @basketRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from basket'**
  String get basketRemove;

  /// No description provided for @basketRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String basketRemoveTitle(String title);

  /// No description provided for @basketEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your basket is empty.'**
  String get basketEmpty;

  /// No description provided for @basketBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse print books'**
  String get basketBrowse;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantityValue.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {count}'**
  String quantityValue(int count);

  /// No description provided for @quantityDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get quantityDecrease;

  /// No description provided for @quantityIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get quantityIncrease;

  /// No description provided for @quantityNoMore.
  ///
  /// In en, this message translates to:
  /// **'No more copies in stock'**
  String get quantityNoMore;

  /// No description provided for @orderReceived.
  ///
  /// In en, this message translates to:
  /// **'Order received'**
  String get orderReceived;

  /// No description provided for @orderEnquiries.
  ///
  /// In en, this message translates to:
  /// **'For any enquiries, please email us at {email}.'**
  String orderEnquiries(String email);

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your purchase'**
  String get checkoutTitle;

  /// No description provided for @checkoutReview.
  ///
  /// In en, this message translates to:
  /// **'Review your order'**
  String get checkoutReview;

  /// No description provided for @checkoutReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Check your details before sending'**
  String get checkoutReviewHint;

  /// No description provided for @checkoutItems.
  ///
  /// In en, this message translates to:
  /// **'Order items'**
  String get checkoutItems;

  /// No description provided for @checkoutTotal.
  ///
  /// In en, this message translates to:
  /// **'Order total'**
  String get checkoutTotal;

  /// No description provided for @checkoutTotalShort.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get checkoutTotalShort;

  /// No description provided for @checkoutDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery details'**
  String get checkoutDelivery;

  /// No description provided for @checkoutName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get checkoutName;

  /// No description provided for @checkoutReceipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get checkoutReceipt;

  /// No description provided for @checkoutEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get checkoutEdit;

  /// No description provided for @checkoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm & send'**
  String get checkoutConfirm;

  /// No description provided for @checkoutUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'The order may have been received. Check your email before trying again.'**
  String get checkoutUnconfirmed;

  /// No description provided for @checkoutUnconfirmedHelp.
  ///
  /// In en, this message translates to:
  /// **'We could not read the server confirmation. Check your inbox or contact {email} before submitting again.'**
  String checkoutUnconfirmedHelp(String email);

  /// No description provided for @checkoutAbroad.
  ///
  /// In en, this message translates to:
  /// **'For purchases outside Malaysia, please email {email}.'**
  String checkoutAbroad(String email);

  /// No description provided for @checkoutSent.
  ///
  /// In en, this message translates to:
  /// **'Your order was submitted successfully.'**
  String get checkoutSent;

  /// No description provided for @checkoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit order. Check your connection and try again.'**
  String get checkoutFailed;

  /// No description provided for @checkoutSending.
  ///
  /// In en, this message translates to:
  /// **'Sending receipt…'**
  String get checkoutSending;

  /// No description provided for @checkoutCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Check email before retrying'**
  String get checkoutCheckEmail;

  /// No description provided for @checkoutReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review order'**
  String get checkoutReviewButton;

  /// No description provided for @checkoutYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Your order'**
  String get checkoutYourOrder;

  /// No description provided for @checkoutYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get checkoutYourDetails;

  /// No description provided for @checkoutEach.
  ///
  /// In en, this message translates to:
  /// **'{price} each'**
  String checkoutEach(String price);

  /// No description provided for @checkoutEnterPostcode.
  ///
  /// In en, this message translates to:
  /// **'Enter postcode'**
  String get checkoutEnterPostcode;

  /// No description provided for @checkoutPostcode.
  ///
  /// In en, this message translates to:
  /// **'Postcode'**
  String get checkoutPostcode;

  /// No description provided for @checkoutPostcodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 5-digit postcode'**
  String get checkoutPostcodeInvalid;

  /// No description provided for @checkoutAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get checkoutAddress;

  /// No description provided for @checkoutState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get checkoutState;

  /// No description provided for @checkoutSelectState.
  ///
  /// In en, this message translates to:
  /// **'Select your state'**
  String get checkoutSelectState;

  /// No description provided for @checkoutRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get checkoutRequired;

  /// No description provided for @checkoutUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload payment receipt'**
  String get checkoutUpload;

  /// No description provided for @checkoutUploadHint.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or PDF · maximum 5 MB'**
  String get checkoutUploadHint;

  /// No description provided for @checkoutReceiptUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected file.'**
  String get checkoutReceiptUnreadable;

  /// No description provided for @checkoutReceiptTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Receipt must be 5 MB or smaller.'**
  String get checkoutReceiptTooLarge;

  /// No description provided for @checkoutReceiptNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please upload your payment receipt.'**
  String get checkoutReceiptNeeded;

  /// No description provided for @checkoutBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Payment by bank transfer'**
  String get checkoutBankTransfer;

  /// No description provided for @checkoutBank.
  ///
  /// In en, this message translates to:
  /// **'Bank: {bank}'**
  String checkoutBank(String bank);

  /// No description provided for @checkoutAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name: {name}'**
  String checkoutAccountName(String name);

  /// No description provided for @checkoutAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number: {number}'**
  String checkoutAccountNumber(String number);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'en',
        'es',
        'fil',
        'fr',
        'hi',
        'id',
        'ms',
        'pt',
        'ru',
        'ta',
        'th',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fil':
      return AppLocalizationsFil();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'ms':
      return AppLocalizationsMs();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'ta':
      return AppLocalizationsTa();
    case 'th':
      return AppLocalizationsTh();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
