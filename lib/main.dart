import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/config/app_config.dart';
import 'package:mobile_app_starter/data/repositories/pokemon_repository.dart';
import 'package:mobile_app_starter/data/services/app_storage.dart';
import 'package:mobile_app_starter/data/services/client.dart';
import 'package:mobile_app_starter/data/services/dio_factory.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';
import 'package:mobile_app_starter/routing/routes.dart';
import 'package:mobile_app_starter/ui/core/themes/app_theme.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorites_bloc.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/pokemon_cubit.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/search_bloc.dart';
import 'package:mobile_app_starter/ui/settings/bloc/settings_cubit.dart';
import 'package:mobile_app_starter/ui/settings/bloc/settings_state.dart';
import 'package:mobile_app_starter/utils/app_bloc_observer.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // One reporting seam for every error source, release included: without
  // these handlers (and the observer's onError) a release build silently
  // discards everything. Wire a crash reporter here when one is adopted.
  FlutterError.onError = FlutterError.presentError;
  WidgetsBinding.instance.platformDispatcher.onError =
      (Object error, StackTrace stackTrace) {
        developer.log(
          'Uncaught platform error',
          name: 'app',
          error: error,
          stackTrace: stackTrace,
        );
        return true;
      };

  // Not awaited: blocking startup on a platform round-trip buys nothing. A
  // phone setting only: Android ignores it on large screens and iPadOS while
  // multitasking is on, so the layouts must hold in landscape too.
  unawaited(
    SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]),
  );
  // Flavour selection: `flutter run --dart-define=ENV_FILE=.env.staging`.
  // These files ship as plaintext assets inside the binary — never put a
  // secret in them, nor in a --dart-define, which can be read back too.
  await AppConfig.load(
    fileName: const String.fromEnvironment(
      'ENV_FILE',
      defaultValue: '.env.dev',
    ),
  );

  // Before any HydratedBloc is constructed.
  HydratedBloc.storage = await buildHydratedStorage(
    (await getApplicationDocumentsDirectory()).path,
  );

  Bloc.observer = AppBlocObserver();

  // The whole object graph. The blocs are not here: their providers in MyApp
  // create them, and close them.
  runApp(
    MyApp(pokemonRepository: PokemonRepository(ClientAPI(dio: createDio()))),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({required this.pokemonRepository, super.key});

  /// One for the whole app: it caches the name index and the details.
  final PokemonRepository pokemonRepository;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GoRouter _router = GoRouter(routes: $appRoutes);

  @override
  void dispose() {
    // GoRouter is a Listenable holding platform hooks; leak_tracker flags an
    // undisposed one in widget tests.
    _router.dispose();
    super.dispose();
  }

  // Ownership rule: `create:` closes what it creates, `.value` leaves it to
  // whoever passed it in.
  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PokemonRepository>.value(
      // Above the blocs, so a screen can build its own cubit from it.
      value: widget.pokemonRepository,
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<PokemonCubit>(
            create: (BuildContext context) =>
                PokemonCubit(context.read<PokemonRepository>()),
          ),
          BlocProvider<SearchBloc>(
            create: (BuildContext context) =>
                SearchBloc(context.read<PokemonRepository>()),
          ),
          BlocProvider<FavoritesBloc>(
            create: (BuildContext context) => FavoritesBloc(),
          ),
          BlocProvider<SettingsCubit>(
            create: (BuildContext context) => SettingsCubit(),
          ),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (BuildContext context, SettingsState settings) =>
              MaterialApp.router(
                builder: (BuildContext context, Widget? child) =>
                    // octo_image, under cached_network_image, still imports
                    // the legacy Material; the bridge maps this app's theme
                    // onto it. Deprecated by design, being a migration shim.
                    // Remove once it migrates.
                    // ignore: deprecated_member_use
                    MaterialUiCompatibilityBridge(child: child!),
                // Localizes the OS task-switcher label too.
                onGenerateTitle: (BuildContext context) =>
                    AppLocalizations.of(context).appTitle,
                routerConfig: _router,
                // Bundles the Material, Widgets and Cupertino delegates too.
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: settings.themeMode,
                locale: settings.locale,
              ),
        ),
      ),
    );
  }
}
