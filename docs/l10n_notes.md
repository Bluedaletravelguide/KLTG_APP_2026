# Translation notes

## City and brand names

No translation contains the city or brand. The names come from `lib/core/config/app_config.dart`, and `test/l10n/arb_test.dart` fails if one is written into a text.

| key | English text now | before |
|---|---|---|
| deleteAccountNewsletter | Also stop the {newsletter} | already had the placeholder |
| splashTagline | The Ultimate {city} Companion | already had the placeholder |
| splashBegin | Begin your {city} journey | already had the placeholder |
| onboardingSlide1Title | Discover {city} like a local | already had the placeholder |
| onboardingSlide1Body | Curated heritage lanes, late-night Jalan Alor eats, urban spas, and weekend events across {city}. | already had the placeholder |
| onboardingSlide2Title | Plan your days in {city} | already had the placeholder |
| onboardingSlide3Body | Read the {appName} e-books in the app, and ask Travel Buddy, our AI assistant, for quick travel tips. | already had the placeholder |
| authSignInTitle | Sign in to {appName} | already had the placeholder |
| authSignInSubtitle | Free for everyone visiting {city} | already had the placeholder |
| authBenefitStampsBody | Check in at {city} landmarks to fill your Passport. | already had the placeholder |
| authBenefitQuizTitle | Daily {city} quiz | already had the placeholder |
| authBenefitQuizBody | Test what you know about {city} every day. | already had the placeholder |
| authBenefitNewsTitle | Monthly {city} updates | already had the placeholder |
| authLegal | By continuing, you agree to {company}'s {terms} and {privacy}. | already had the placeholder |
| authWelcomeBody | Your account is ready. Start exploring {city}. | already had the placeholder |
| eventsThisWeekTitle | This week in {city} | already had the placeholder |
| eventsGuestNoCount | Free events in {city} every week. | already had the placeholder |
| quizGuestTeaser | Play a 3-question {city} quiz every day and earn points. Sign in free to play. | already had the placeholder |
| passportProgress | {collected} of {total} {city} Stamps collected | already had the placeholder |
| passportCompleteTitle | Passport Complete — All {total} {city} Stamps Inked! | already had the placeholder |
| rewardsSmallPrint | Limited quantity · Collect at the {appName} office · T&C apply | already had the placeholder |
| rewardsEarnStamps | {city} stamps | already had the placeholder |
| rewardsSourceStamp | {city} stamp | already had the placeholder |
| cityHighlights | {city} Highlights | KL Highlights |
| cityExplore | Explore {city} | Explore KL |
| cityBeyond | Beyond {city} | Beyond KL |
| cityGlance | {city} @ A Glance | KL @ A Glance |
| cityGettingAround | Getting Around {city} | Getting Around KL |
| cityKids | {city} 4 Kids | KL 4 Kids |
| cityArtScene | {city} Art Scene | KL Art Scene |
| guestSearchLabel | Search {cityFull} | Search Kuala Lumpur |
| guestDailyQuiz | Daily {city} Quiz | Daily KL Quiz |
| guestEbooksLabel | {appName} E-Books | KL The Guide E-Books |
| tripTitle | My {city} Trip | My KL Trip |
| tripReminderDenied | Notifications are off for {appName} | Notifications are off for KL The Guide |
| tripShareHeading | My Trip — {appName} | My Trip — KL The Guide |
| profileMemberFallback | {program} member | KL Buddy member |
| profileNewsletter | Send me monthly {city} updates | Send me monthly KL updates |
| ourCompanyDescription | {appName} is a quarterly guidebook, first published in August 2007. We are a free travel guidebook that helps travellers make their travel plans aroun… | KL The Guide is a quarterly guidebook, first published in August 2007. We are a free trave… |
| glanceBody1 | {cityFull} city centre ({city}) is renowned for its tall, futuristic skyscrapers and modern structures. Yet, to experience {city}, you are going to ha… | Kuala Lumpur city center (KL) is renowned for its tall, futuristic skyscrapers and modern … |
| glanceBody2 | {city}'s establishment was almost an accident. In 1857, 87 Chinese prospectors, looking for tin, arrived at the meeting point of the Klang and Gombak … | KL s establishment was almost an accident. In 1857, 87 Chinese prospectors, looking for ti… |
| lrtDescription | The Light Rail Transit (LRT) is one of the most commonly used public rail transport. The LRT is divided into two lines: Ampang/Sri Petaling and Kelana… | The Light Rail Transit (LRT) is one of the most commonly used public rail transport. The L… |
| klMonorailDescription | The KL Monorail is a simple yet well-connected train system which runs between {cityFull}’s transport hub KL Sentral and Titiwangsa in the heart of th… | The KL Monorail is a simple yet well-connected train system which runs between Kuala Lumpu… |
| weatherDescription | The climate in {city} is quite humid all year-round. Anyone travelling to {city} must always be ready for rains at any time of the year. Regardless, t… | The climate in KL is quite humid all year-round. Anyone travelling to KL must always be re… |
| mapsSubtitle | Find landmarks around {cityFull} | hard-coded in the code |
| categoryCityHeritage | {city} Heritage | hard-coded in the code |
| searchIntro | Search shops, stays, spas, medical tourism, and Beyond {city} by name. | hard-coded in the code |
| buddySubtitle | Ask anything about {city} | hard-coded in the code |
| buddyGreeting | Hi there! 👋 I'm Travel Buddy, your friendly travel guide! Ask me about {city}'s amazing food and exciting sights, or let me help you plan your perfec… | hard-coded in the code |
| buddyReplyItinerary | Plan 2-day {city} itinerary | hard-coded in the code |
| homeWeather | {cityFull} weather: {temperature}, {conditions} | hard-coded in the code |
| homeHighlightsBody | Immerse yourself in the best of {cityFull} with our curated highlights. Start planning your trip today! | hard-coded in the code |
| passportCardGuest | Collect stamps and points as you explore {cityFull}. Create a free account to start your passport. | hard-coded in the code |
| eventsPushTitle | New free events in {city} | hard-coded in the code |

Also from `AppConfig`, without a text of their own: the Passport title (header, guest home, Welcome stamp) = `passportName`; the app title = `appName`; the order e-mail = `orderEmail`; "Selamat Datang" and "Hebat!" = `localWelcome`, `localWellDone` (local greetings, the same in every language).

Left as they are, because they are proper names or content about this city: KL Sentral, KL Monorail and RapidKL in the transport texts (`klMonorailTitle`, `klMonorailDescription`, `rapidKLBusTitle`, `rapidKLBusDescription`); Bukit Bintang, Batu Caves and Jalan Alor in example texts; "Kuala Lumpur" in the list of states at checkout. Another city app needs its own transport and "at a glance" texts.

## English left in the code on purpose

**Names, not translated**
- Languages in their own name, countries, Malaysian states, bank details, landmark names (`data/landmarks.dart`), book and series titles, Travel Buddy, Google Maps, Facebook, Instagram.

**Stored or sent values, translated only when shown**
- Categories (`Shop`, `Spa`, `Stay`, `Explore KL`, …), landmark types, weather descriptions, "Day N" of a saved trip. Saved places keep the sub-category name they were saved with.
- Travel Buddy's words for searches and its keyword lists.

**Waiting for T36 (server content)**
- Everything from the server, including its error messages, and the offline copies in `data/content_fallbacks.dart` and `fetchSiteInfo`.
- Travel Buddy's offline answers (`services/travel_buddy.dart`, `data/travel_playbook.dart`).
- The long series descriptions in `bookShop.dart`.

**Old code no page opens any more**
- `camera_scanner_page`, `checkout_page`, `currency_converter_page`, `event`, `explorekl`, `image_data`, `onboarding_page`, `phrasebook_page`, `safety_page`, `settings_page` (partly), `sign_in_prompt`, `sign_in_sheet`, `theme_preview_screen`, `travel_tools_page`, `trip_planner_page`; `HomeScreenV2`, `MyHomePage`, `BlogListScreen` and the old `Ebook` page; `OrderRepository`.

**Developers only**
- Log and exception texts that are never shown, and `auth_debug_page`.
