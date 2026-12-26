// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get languageName => 'Italiano';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsSameAsDevice => 'Come il dispositivo';

  @override
  String get pokedexLoading => 'Caricamento Pokémon...';

  @override
  String get pokedexLoadingMore => 'Caricamento altri Pokémon...';

  @override
  String get pokedexEmpty => 'Nessun Pokémon trovato';

  @override
  String get pokedexRetry => 'Riprova';

  @override
  String get pokedexLoadMoreFailed => 'Impossibile caricare altri Pokémon.';

  @override
  String pokemonNumber(String number) {
    return 'n. $number';
  }

  @override
  String pokemonHeight(double meters) {
    final intl.NumberFormat metersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String metersString = metersNumberFormat.format(meters);

    return 'A: $metersString m';
  }

  @override
  String pokemonWeight(double kilograms) {
    final intl.NumberFormat kilogramsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String kilogramsString = kilogramsNumberFormat.format(kilograms);

    return 'P: $kilogramsString kg';
  }

  @override
  String pokemonTypeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tipi',
      one: '1 tipo',
      zero: 'Nessun tipo',
    );
    return '$_temp0';
  }

  @override
  String pokemonType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'normal': 'Normale',
      'fire': 'Fuoco',
      'water': 'Acqua',
      'electric': 'Elettro',
      'grass': 'Erba',
      'ice': 'Ghiaccio',
      'fighting': 'Lotta',
      'poison': 'Veleno',
      'ground': 'Terra',
      'flying': 'Volante',
      'psychic': 'Psico',
      'bug': 'Coleottero',
      'rock': 'Roccia',
      'ghost': 'Spettro',
      'dragon': 'Drago',
      'dark': 'Buio',
      'steel': 'Acciaio',
      'fairy': 'Folletto',
      'stellar': 'Astrale',
      'other': '$type',
    });
    return '$_temp0';
  }

  @override
  String get searchHint => 'Cerca Pokémon';

  @override
  String get searchClear => 'Cancella ricerca';

  @override
  String searchNoResults(String query) {
    return 'Nessun Pokémon corrisponde a “$query”';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risultati',
      one: '1 risultato',
    );
    return '$_temp0';
  }

  @override
  String get favoriteAdd => 'Aggiungi ai preferiti';

  @override
  String get favoriteRemove => 'Rimuovi dai preferiti';

  @override
  String get favoritesTitle => 'Preferiti';

  @override
  String get favoritesEmpty =>
      'Ancora nessun preferito. Tocca il cuore di un Pokémon per aggiungerlo qui.';

  @override
  String get detailHeight => 'Altezza';

  @override
  String get detailWeight => 'Peso';

  @override
  String get detailTypes => 'Tipi';

  @override
  String get detailStats => 'Statistiche base';

  @override
  String get detailAbilities => 'Abilità';

  @override
  String get detailAbilityHidden => 'nascosta';

  @override
  String get detailBaseExperience => 'Esperienza base';

  @override
  String get statHp => 'PS';

  @override
  String get statAttack => 'Attacco';

  @override
  String get statDefense => 'Difesa';

  @override
  String get statSpecialAttack => 'Att. Sp.';

  @override
  String get statSpecialDefense => 'Dif. Sp.';

  @override
  String get statSpeed => 'Velocità';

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
  String get errorNetwork =>
      'Impossibile raggiungere il server. Controlla la connessione.';

  @override
  String get errorTimeout => 'Il server ci mette troppo a rispondere. Riprova.';

  @override
  String get errorNotFound => 'Questo Pokémon non esiste.';

  @override
  String get errorUnauthorized => 'Sessione scaduta. Accedi di nuovo.';

  @override
  String get errorServer => 'Il server ha un problema. Riprova più tardi.';

  @override
  String get errorUnexpected => 'Qualcosa è andato storto. Riprova.';
}
