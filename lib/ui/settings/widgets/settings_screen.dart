import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';
import 'package:mobile_app_starter/ui/core/widgets/section_title.dart';
import 'package:mobile_app_starter/ui/settings/bloc/settings_cubit.dart';
import 'package:mobile_app_starter/ui/settings/bloc/settings_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SettingsCubit cubit = context.read<SettingsCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: <Widget>[
            RadioGroup<ThemeMode>(
              groupValue: state.themeMode,
              onChanged: (ThemeMode? themeMode) =>
                  cubit.setThemeMode(themeMode ?? ThemeMode.system),
              child: _Section(
                title: l10n.settingsTheme,
                children: <Widget>[
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text(l10n.settingsSameAsDevice),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text(l10n.settingsThemeLight),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text(l10n.settingsThemeDark),
                  ),
                ],
              ),
            ),
            RadioGroup<Locale?>(
              groupValue: state.locale,
              onChanged: cubit.setLocale,
              child: _Section(
                title: l10n.settingsLanguage,
                children: <Widget>[
                  RadioListTile<Locale?>(
                    value: null,
                    title: Text(l10n.settingsSameAsDevice),
                  ),
                  // A new ARB file is enough to add a language here. Each one
                  // is under its own name, or whoever picked the wrong one
                  // could not find the way back.
                  for (final Locale locale in AppLocalizations.supportedLocales)
                    RadioListTile<Locale?>(
                      value: locale,
                      title: Text(lookupAppLocalizations(locale).languageName),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: SectionTitle(title),
        ),
        ...children,
      ],
    );
  }
}
