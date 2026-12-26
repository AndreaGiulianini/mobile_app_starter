import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/data/services/app_storage.dart';
import 'package:mobile_app_starter/ui/settings/bloc/settings_cubit.dart';
import 'package:mobile_app_starter/ui/settings/bloc/settings_state.dart';

void main() {
  group('SettingsCubit', () {
    setUp(() => HydratedBloc.storage = InMemoryStorage());

    test('follows the device until the user chooses', () {
      expect(SettingsCubit().state, const SettingsState());
    });

    test('changing one setting leaves the other alone', () {
      final SettingsCubit cubit = SettingsCubit()
        ..setThemeMode(ThemeMode.dark)
        ..setLocale(const Locale('it'));

      expect(
        cubit.state,
        const SettingsState(themeMode: ThemeMode.dark, locale: Locale('it')),
      );
    });

    test('goes back to the language of the device', () {
      final SettingsCubit cubit = SettingsCubit()
        ..setLocale(const Locale('it'))
        ..setLocale(null);

      expect(cubit.state.locale, isNull);
    });

    test('the next run starts from the same choices', () async {
      final SettingsCubit cubit = SettingsCubit()
        ..setThemeMode(ThemeMode.dark)
        ..setLocale(const Locale('it'));
      await cubit.close();

      expect(SettingsCubit().state, cubit.state);
    });

    test('an unknown value falls back without losing the other', () {
      final SettingsCubit cubit = SettingsCubit();

      expect(
        cubit.fromJson(<String, dynamic>{
          'v': 1,
          'themeMode': 'dark',
          'locale': 'tlh',
        }),
        const SettingsState(themeMode: ThemeMode.dark),
      );
      expect(
        cubit.fromJson(<String, dynamic>{
          'v': 1,
          'themeMode': 'sepia',
          'locale': 'it',
        }),
        const SettingsState(locale: Locale('it')),
      );
    });

    test('a payload of another version is ignored', () {
      expect(
        SettingsCubit().fromJson(<String, dynamic>{'v': 2, 'locale': 'it'}),
        isNull,
      );
    });
  });
}
