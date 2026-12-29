import 'package:kltheguide/core/config/app_config.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// The name to show for a category: one from the server (partners, vouchers,
/// quiz, events), saved with trips and saved places, or used as an id by
/// search. All of those are English keys that never change with the
/// language: compare and store the key, and only show this. A category
/// without a label here shows its key.
String categoryName(AppLocalizations l, String stored) => switch (stored) {
      'KL Highlights' => l.cityHighlights(AppConfig.cityShort),
      'Explore KL' => l.cityExplore(AppConfig.cityShort),
      'Beyond KL' => l.cityBeyond(AppConfig.cityShort),
      'KL for Kids' => l.cityKids(AppConfig.cityShort),
      'Medical Tourism' => l.medicalTourism,
      'Shop' => l.categoryShop,
      'Spa' => l.categorySpa,
      'Stay' => l.categoryStay,
      'Blog' => l.blog,
      'Landmark' => l.categoryLandmark,
      'Event' => l.categoryEvent,
      'Historical Sites' => l.historicalSites,
      'Places of Worship' => l.placesOfWorship,
      'Nightlife' => l.profileInterestNightlife,
      'Food' => l.profileInterestFood,
      'Activity' => l.categoryActivity,
      'Attraction' => l.categoryAttraction,
      'Café' => l.categoryCafe,
      'Culture' => l.profileInterestCulture,
      'Festival' => l.categoryFestival,
      'Getting Around' => l.categoryGettingAround,
      'Hotel' => l.categoryHotel,
      'KL Heritage' => l.categoryCityHeritage(AppConfig.cityShort),
      'Landmarks' => l.categoryLandmarks,
      'Language' => l.categoryLanguage,
      'Market' => l.categoryMarket,
      'Music' => l.categoryMusic,
      'Nature' => l.profileInterestNature,
      'Restaurant' => l.categoryRestaurant,
      'Shopping' => l.profileInterestShopping,
      'Sports' => l.categorySports,
      'Workshop' => l.categoryWorkshop,
      // Another city's own "<city> Heritage".
      _ when stored == '${AppConfig.cityShort} Heritage' =>
        l.categoryCityHeritage(AppConfig.cityShort),
      _ => stored,
    };

/// The name of a weather condition from `data/models/weather.dart`.
String weatherName(AppLocalizations l, String description) =>
    switch (description) {
      'Clear Sky' => l.weatherClear,
      'Mostly Clear' => l.weatherMostlyClear,
      'Partly Cloudy' => l.weatherPartlyCloudy,
      'Overcast' => l.weatherOvercast,
      'Foggy' => l.weatherFoggy,
      'Drizzle' => l.weatherDrizzle,
      'Rainy' => l.weatherRainy,
      'Snowy' => l.weatherSnowy,
      'Showers' => l.weatherShowers,
      'Thunderstorm' => l.weatherThunderstorm,
      _ => description,
    };
