import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';
import 'package:mobile_app_starter/ui/settings/bloc/settings_state.dart';

/// Theme and language, persisted across restarts.
class SettingsCubit extends HydratedCubit<SettingsState> {
  SettingsCubit() : super(const SettingsState());

  void setThemeMode(ThemeMode themeMode) =>
      emit(SettingsState(themeMode: themeMode, locale: state.locale));

  /// Null goes back to the language of the device.
  void setLocale(Locale? locale) =>
      emit(SettingsState(themeMode: state.themeMode, locale: locale));

  /// Bumped when the persisted shape changes, as in `FavoritesBloc`.
  static const int _schemaVersion = 1;

  /// Each value is read on its own: one this version does not know, such as a
  /// language since removed, falls back to its default and leaves the other.
  @override
  SettingsState? fromJson(Map<String, dynamic> json) {
    if (json['v'] != _schemaVersion) {
      return null;
    }
    return SettingsState(
      themeMode:
          ThemeMode.values.asNameMap()[json['themeMode']] ?? ThemeMode.system,
      locale: AppLocalizations.supportedLocales
          .where((Locale locale) => locale.toLanguageTag() == json['locale'])
          .firstOrNull,
    );
  }

  @override
  Map<String, dynamic>? toJson(SettingsState state) => <String, dynamic>{
    'v': _schemaVersion,
    'themeMode': state.themeMode.name,
    'locale': state.locale?.toLanguageTag(),
  };
}
