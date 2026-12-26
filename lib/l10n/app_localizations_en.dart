// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get languageName => 'English';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSameAsDevice => 'Same as the device';

  @override
  String get pokedexLoading => 'Loading Pokémon...';

  @override
  String get pokedexLoadingMore => 'Loading more Pokémon...';

  @override
  String get pokedexEmpty => 'No Pokémon found';

  @override
  String get pokedexRetry => 'Retry';

  @override
  String get pokedexLoadMoreFailed => 'Couldn\'t load more Pokémon.';

  @override
  String pokemonNumber(String number) {
    return '#$number';
  }

  @override
  String pokemonHeight(double meters) {
    final intl.NumberFormat metersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String metersString = metersNumberFormat.format(meters);

    return 'H: $metersString m';
  }

  @override
  String pokemonWeight(double kilograms) {
    final intl.NumberFormat kilogramsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String kilogramsString = kilogramsNumberFormat.format(kilograms);

    return 'W: $kilogramsString kg';
  }

  @override
  String pokemonTypeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count types',
      one: '1 type',
      zero: 'No types',
    );
    return '$_temp0';
  }

  @override
  String pokemonType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'normal': 'Normal',
      'fire': 'Fire',
      'water': 'Water',
      'electric': 'Electric',
      'grass': 'Grass',
      'ice': 'Ice',
      'fighting': 'Fighting',
      'poison': 'Poison',
      'ground': 'Ground',
      'flying': 'Flying',
      'psychic': 'Psychic',
      'bug': 'Bug',
      'rock': 'Rock',
      'ghost': 'Ghost',
      'dragon': 'Dragon',
      'dark': 'Dark',
      'steel': 'Steel',
      'fairy': 'Fairy',
      'stellar': 'Stellar',
      'other': '$type',
    });
    return '$_temp0';
  }

  @override
  String get searchHint => 'Search Pokémon';

  @override
  String get searchClear => 'Clear search';

  @override
  String searchNoResults(String query) {
    return 'No Pokémon matches “$query”';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get favoriteAdd => 'Add to favourites';

  @override
  String get favoriteRemove => 'Remove from favourites';

  @override
  String get favoritesTitle => 'Favourites';

  @override
  String get favoritesEmpty =>
      'No favourites yet. Tap the heart on a Pokémon to add it here.';

  @override
  String get detailHeight => 'Height';

  @override
  String get detailWeight => 'Weight';

  @override
  String get detailTypes => 'Types';

  @override
  String get detailStats => 'Base stats';

  @override
  String get detailAbilities => 'Abilities';

  @override
  String get detailAbilityHidden => 'hidden';

  @override
  String get detailBaseExperience => 'Base experience';

  @override
  String get statHp => 'HP';

  @override
  String get statAttack => 'Attack';

  @override
  String get statDefense => 'Defense';

  @override
  String get statSpecialAttack => 'Sp. Atk';

  @override
  String get statSpecialDefense => 'Sp. Def';

  @override
  String get statSpeed => 'Speed';

  @override
  String valueMeters(double meters) {
    final intl.NumberFormat metersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String metersString = metersNumberFormat.format(meters);

    return '$metersString m';
  }

  @override
  String valueKilograms(double kilograms) {
    final intl.NumberFormat kilogramsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String kilogramsString = kilogramsNumberFormat.format(kilograms);

    return '$kilogramsString kg';
  }

  @override
  String get errorNetwork => 'Can\'t reach the server. Check your connection.';

  @override
  String get errorTimeout =>
      'The server is taking too long to answer. Try again.';

  @override
  String get errorNotFound => 'This Pokémon doesn\'t exist.';

  @override
  String get errorUnauthorized => 'Your session has expired. Log in again.';

  @override
  String get errorServer => 'The server has a problem. Try again later.';

  @override
  String get errorUnexpected => 'Something went wrong. Try again.';
}
