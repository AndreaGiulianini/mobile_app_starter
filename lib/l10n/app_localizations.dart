import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// Application title. Shown in the app bar and in the OS task switcher.
  ///
  /// In en, this message translates to:
  /// **'Pokédex'**
  String get appTitle;

  /// The name of this language in the language itself, for the list in the settings.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// Title of the settings screen and label of its tab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Heading above the light/dark choices.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Always the light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Always the dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Heading above the list of languages.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// First choice for both theme and language: follow the system setting.
  ///
  /// In en, this message translates to:
  /// **'Same as the device'**
  String get settingsSameAsDevice;

  /// Full-screen message shown while the first page of Pokémon is being fetched.
  ///
  /// In en, this message translates to:
  /// **'Loading Pokémon...'**
  String get pokedexLoading;

  /// Inline message shown below the grid while the next page is being fetched.
  ///
  /// In en, this message translates to:
  /// **'Loading more Pokémon...'**
  String get pokedexLoadingMore;

  /// Shown when the API returns successfully but with an empty list.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon found'**
  String get pokedexEmpty;

  /// Label of the button that re-runs the request after a failure.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pokedexRetry;

  /// Shown below the grid, next to a Retry button, when fetching the next page fails; the list already on screen is kept.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more Pokémon.'**
  String get pokedexLoadMoreFailed;

  /// National Pokédex number shown on a Pokémon card. Zero-padded by the caller.
  ///
  /// In en, this message translates to:
  /// **'#{number}'**
  String pokemonNumber(String number);

  /// Height of a Pokémon in metres, shown on the card. The decimal separator follows the locale.
  ///
  /// In en, this message translates to:
  /// **'H: {meters} m'**
  String pokemonHeight(double meters);

  /// Weight of a Pokémon in kilograms, shown on the card. The decimal separator follows the locale.
  ///
  /// In en, this message translates to:
  /// **'W: {kilograms} kg'**
  String pokemonWeight(double kilograms);

  /// Screen-reader label for the row of type chips on a Pokémon card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No types} =1{1 type} other{{count} types}}'**
  String pokemonTypeCount(int count);

  /// Name of a Pokémon type, as in the games. The key is the API name; an unknown one is shown as it is.
  ///
  /// In en, this message translates to:
  /// **'{type, select, normal{Normal} fire{Fire} water{Water} electric{Electric} grass{Grass} ice{Ice} fighting{Fighting} poison{Poison} ground{Ground} flying{Flying} psychic{Psychic} bug{Bug} rock{Rock} ghost{Ghost} dragon{Dragon} dark{Dark} steel{Steel} fairy{Fairy} stellar{Stellar} other{{type}}}'**
  String pokemonType(String type);

  /// Placeholder inside the search field in the Pokedex app bar.
  ///
  /// In en, this message translates to:
  /// **'Search Pokémon'**
  String get searchHint;

  /// Tooltip and screen-reader label of the button that empties the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Shown when a search returns nothing.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon matches “{query}”'**
  String searchNoResults(String query);

  /// Header above the search results list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchResultCount(int count);

  /// Accessibility label for the favourite toggle when not yet favourited.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get favoriteAdd;

  /// Accessibility label for the favourite toggle when already favourited.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get favoriteRemove;

  /// Title of the favourites screen and label of its tab.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favoritesTitle;

  /// Shown on the favourites screen when there are none.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet. Tap the heart on a Pokémon to add it here.'**
  String get favoritesEmpty;

  /// Stat label on the detail screen.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get detailHeight;

  /// Stat label on the detail screen.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get detailWeight;

  /// Section heading above the type chips on the detail screen.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get detailTypes;

  /// Section heading above the base-stat bars.
  ///
  /// In en, this message translates to:
  /// **'Base stats'**
  String get detailStats;

  /// Section heading above the ability chips.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get detailAbilities;

  /// Badge marking an ability the API flags as hidden.
  ///
  /// In en, this message translates to:
  /// **'hidden'**
  String get detailAbilityHidden;

  /// Stat label for base_experience.
  ///
  /// In en, this message translates to:
  /// **'Base experience'**
  String get detailBaseExperience;

  /// Base stat: hit points.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get statHp;

  /// Base stat: physical attack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get statAttack;

  /// Base stat: physical defense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get statDefense;

  /// Base stat: special attack, abbreviated to fit a narrow label column.
  ///
  /// In en, this message translates to:
  /// **'Sp. Atk'**
  String get statSpecialAttack;

  /// Base stat: special defense, abbreviated.
  ///
  /// In en, this message translates to:
  /// **'Sp. Def'**
  String get statSpecialDefense;

  /// Base stat: speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get statSpeed;

  /// Height with no prefix, for the detail screen where the row already carries a Height label.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String valueMeters(double meters);

  /// Weight with no prefix, for the detail screen where the row already carries a Weight label.
  ///
  /// In en, this message translates to:
  /// **'{kilograms} kg'**
  String valueKilograms(double kilograms);

  /// NetworkException: no connection, or a certificate problem.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get errorNetwork;

  /// RequestTimeoutException.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to answer. Try again.'**
  String get errorTimeout;

  /// NotFoundException, e.g. a link to an id the API does not have.
  ///
  /// In en, this message translates to:
  /// **'This Pokémon doesn\'t exist.'**
  String get errorNotFound;

  /// UnauthorizedException. PokeAPI never returns it.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Log in again.'**
  String get errorUnauthorized;

  /// ServerException.
  ///
  /// In en, this message translates to:
  /// **'The server has a problem. Try again later.'**
  String get errorServer;

  /// Every failure without a message of its own.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnexpected;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
