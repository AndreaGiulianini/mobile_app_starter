# Mobile App Starter - Flutter Pokédex

A modern Flutter application showcasing best practices for mobile development:
a Pokédex with infinite scroll, debounced search, persisted favourites and a
detail screen, built on BLoC with a clean layered architecture.

📐 **[ARCHITECTURE.md](ARCHITECTURE.md)** — why the project is shaped this way.
Read it before adding a feature; it covers the Bloc-vs-Cubit split, state
design, DI lifetimes, and a routing rule that fails *silently* if you miss it.

## 🚀 Features

- **State Management**: BLoC — `Cubit` for simple flows, event-driven `Bloc`
  with `EventTransformer`s where concurrency matters, sealed states with
  exhaustive `switch`, and a global `BlocObserver`
- **Infinite Scroll**: Pagination with parallel detail requests, bounded and cached
- **Debounced Search**: `bloc_concurrency` `restartable()` + debounce, so typing
  issues one request and stale results can never overwrite fresh ones
- **Favourites**: a tab of their own, kept in a `HydratedBloc` across restarts,
  with `BlocSelector` so toggling one heart rebuilds one widget rather than the
  whole grid
- **Detail Screen**: typed route with a path parameter, Hero transition, and a
  route-scoped Cubit
- **Repository Layer**: `RepositoryProvider` between the blocs and the API,
  with a cached name index behind search and models of its own, so the shape of the
  JSON stays out of the app
- **Dependency Injection**: constructors, with the graph composed in `main()`; no
  service locator
- **Type-safe Routing**: go_router with code generation
- **Environment Configuration**: development, staging and production values, chosen
  when the app is built
- **Tabs**: a typed `StatefulShellRoute`, so each tab keeps its scroll position
  and its open screens
- **Settings**: theme and language chosen in the app or taken from the device,
  in a `HydratedCubit`
- **Theming**: Material 3, light and dark
- **Error Handling**: a sealed exception hierarchy, localized by type in the UI
- **Localization**: Built-in `gen_l10n` with ARB files and type-safe getters
- **Network Layer**: Dio with custom error handling and logging
- **Code Generation**: build_runner for routes and JSON serialization
- **Performance Optimized**: Widget keys, const constructors, and efficient rebuilds
- **Design System**: `material_ui`, the standalone Material package split out of the SDK in Flutter 3.47
- **Tested**: blocs, cubits, repository, API, router, UI, and the app as a whole
- **CI**: GitHub Actions runs `dart format --set-exit-if-changed`, `flutter analyze` and `flutter test` on every push and PR

## 📁 Project Structure

```
lib/
├── main.dart                       # Composes the object graph, starts the app
├── config/
│   └── app_config.dart            # Environment values, timeouts, page size
│
├── data/                           # Where the data comes from, by type
│   ├── models/                    # The API responses (JSON) and `toDomain()`
│   ├── repositories/
│   │   └── pokemon_repository.dart # Caching and hydration, used by the blocs
│   └── services/
│       ├── pokemon_api.dart       # The endpoints, one method each
│       ├── dio_factory.dart       # Base URL, timeouts, debug logging
│       ├── app_exception_mapper.dart # Dio and parsing errors → AppException
│       └── app_storage.dart       # HydratedBloc storage, survives corruption
│
├── domain/                         # What both the data and the UI layer know
│   ├── app_exception.dart         # Sealed exception hierarchy
│   └── models/                    # Pokemon, PokemonPage
│
├── ui/                             # What the user sees, by feature
│   ├── core/                      # Shared by several features
│   │   ├── app_exception_l10n.dart # What the user reads for each exception
│   │   ├── artwork.dart           # Native artwork size, caps image decoding
│   │   ├── themes/                # Material 3 theme, Pokémon type colours
│   │   └── widgets/               # Grid, card, type chip, heart, state views
│   ├── pokedex/                   # Paginated list and search
│   │   ├── bloc/                  # PokemonCubit, SearchBloc
│   │   └── widgets/               # The screen and the search field
│   ├── pokemon_detail/
│   │   ├── bloc/                  # Route-scoped cubit
│   │   └── widgets/               # The screen, stat bars, ability chips
│   ├── favorites/
│   │   ├── bloc/                  # FavoritesBloc (ids), FavoritePokemonCubit
│   │   └── widgets/
│   └── settings/                  # Theme and language
│       ├── bloc/
│       └── widgets/
│
├── routing/
│   ├── app_shell.dart             # Navigation bar around the tabs
│   └── routes.dart                # Typed routes (go_router)
│
├── l10n/                           # ARB files and the generated localizations
└── utils/                          # Small helpers without a layer of their own

test/                               # Same folders as lib/
├── app_test.dart                   # MyApp with its real providers
└── helpers/                        # Fixtures, pumpApp, a hand-rolled Dio adapter
```

This is the layout of [Flutter's architecture guide](https://docs.flutter.dev/app-architecture/case-study#package-structure):
data by type, because every screen can use it, and UI by feature, because each
screen has its own. The guide calls the logic folders `view_models/`; here they
are `bloc/`, the name the Bloc examples use.

To add a feature, create `ui/<feature>/` with `bloc/` and `widgets/`, then its
route in `routing/routes.dart`.

## 🏗️ Architecture

The short version:

```
Widget  ──dispatch──▶  Bloc / Cubit  ──▶  Repository  ──▶  PokemonApi  ──▶  PokeAPI
   ▲                        │
   └────── State ───────────┘
```

- **`Cubit`** for plain commands (the list, the detail screen).
- **`Bloc`** where the *stream of inputs* needs transforming — search debounces
  and cancels in-flight requests via an `EventTransformer`.
- **Sealed states** consumed with exhaustive `switch`, so adding a state is a
  compile error rather than a blank screen.
- **All state lives in the state** — no view state in mutable fields.
- **Constructor injection** — `main()` composes the graph, `RepositoryProvider`
  and `BlocProvider` hand it to the screens.
- **`AppBlocObserver`** logs every bloc's lifecycle in debug.

**→ [ARCHITECTURE.md](ARCHITECTURE.md) explains the reasoning**, including why
each bloc widget was chosen, how search works without a search endpoint, and the
testing seams.


## 🌱 Start Your Own Project

Press **Use this template** on GitHub, clone the new repository, and give the app
its own identity:

```bash
NAME=my_app           # Dart package: lowercase, with underscores
ID=com.example.myapp  # Android and iOS: no underscores (iOS), no hyphens (Android)

git grep -lz mobile_app_starter | xargs -0 perl -pi -e "s/mobile_app_starter/$NAME/g"
git grep -lz com.starter.mobile_app | xargs -0 perl -pi -e "s/com\.starter\.mobile_app/$ID/g"

KOTLIN=android/app/src/main/kotlin
mkdir -p "$KOTLIN/$(dirname "$(echo $ID | tr . /)")"
git mv $KOTLIN/com/starter/mobile_app "$KOTLIN/$(echo $ID | tr . /)"

flutter pub get
dart fix --apply && dart format .   # the imports change order with the name
```

The name under the icon is `android:label` in `AndroidManifest.xml` and
`CFBundleDisplayName` in `ios/Runner/Info.plist`; the title inside the app is
`appTitle` in the ARB files. Then replace the Pokédex: start from the endpoints in
`data/services/`, and follow the compiler up to `ui/`.

## 🔧 Setup and Installation

### Prerequisites
- Flutter 3.50.4, pinned in `.fvmrc`. With [FVM](https://fvm.app), run `fvm use`
  and prefix the commands below with `fvm`; CI reads the same file. Without it,
  any Flutter from 3.50 on works
- JDK 17 or later for Android builds. Android Studio's bundled JBR is enough:
  ```bash
  flutter config --jdk-dir="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
  ```
  To run `./gradlew` directly, also set `org.gradle.java.home` in your personal
  `~/.gradle/gradle.properties` (not in this repo — it is machine-specific).
- Xcode for iOS builds (built with 26.6). The plugins come through Swift Package
  Manager, so CocoaPods is not needed

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd mobile_app_starter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Environment configuration — nothing to create**

   The app runs without any setup, with the values of `.env.dev`. To build it for
   another environment, pass its file:
   ```bash
   flutter run --dart-define-from-file=.env.staging
   flutter build apk --release --dart-define-from-file=.env.prod
   ```

   Flutter compiles the values into the app, and `AppConfig`
   (`lib/config/app_config.dart`) reads them. To add one, add it there and to the
   three files: a test checks that they match.

   **⚠️ Never put a secret in these files.** Whatever is compiled into an app can be
   read back out of it. A real secret stays on a server.

4. **Generate code**
   ```bash
   flutter pub get                                            # also runs gen-l10n
   dart run build_runner build --delete-conflicting-outputs   # routes + JSON
   ```
   The two generators are independent: `gen_l10n` lives inside the Flutter
   tool and only reads `.arb` files, `build_runner` only reads annotated Dart.

5. **Run the app**
   ```bash
   flutter run
   ```

## 📝 Common Commands

### Code Generation
Generate routes and JSON serialization:
```bash
dart run build_runner build --delete-conflicting-outputs
```

Watch mode for continuous generation:
```bash
dart run build_runner watch --delete-conflicting-outputs
```

### Code Quality

Format all files (width is pinned to 80 in `analysis_options.yaml`):
```bash
dart format .
```

Apply automatic fixes:
```bash
dart fix --apply
```

Run analyzer:
```bash
flutter analyze
```

### Testing
```bash
flutter test
```
Uses `bloc_test` and `mocktail` (no code generation). Each layer mocks the one
below: blocs and widgets mock `PokemonRepository`, the repository mocks
`PokemonApi`, and the tests of `PokemonApi` swap Dio's `HttpClientAdapter`, so
parsing and error mapping run for real. Widget fixtures have no `imageUrl`, so no
image is loaded.

### Dependency Management

Check for available updates:
```bash
flutter pub upgrade --major-versions
```

Update dependencies:
```bash
flutter pub upgrade
```

Show outdated packages:
```bash
flutter pub outdated
```

### Building

Build debug APK:
```bash
flutter build apk --debug
```

Build release APK:
```bash
flutter build apk --release --dart-define-from-file=.env.prod
```

Build iOS app:
```bash
flutter build ios --release --dart-define-from-file=.env.prod
```

Clean build files:
```bash
flutter clean
```

### Signing the Android App

Without a key of your own, release builds are signed with the debug key: enough to
install them on a device, but the Play Store refuses them. To publish:

1. Create the key, once, and keep a copy of it somewhere safe:
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties`. Git ignores it, and the key too:
   ```properties
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=/Users/<you>/upload-keystore.jks
   ```
3. Build the bundle for the store:
   ```bash
   flutter build appbundle --release --dart-define-from-file=.env.prod
   ```

For iOS, choose your team in Xcode, under *Signing & Capabilities*.

## 🎨 Theming

The app uses Material 3. Both schemes are built with `ColorScheme.fromSeed`,
then `copyWith` pins the brand colours:

- **Light Mode Primary**: #DC0A2D (Pokemon Red) — also the light seed
- **Light Mode Secondary**: #3B4CCA (Pokemon Blue)
- **Dark Mode Primary**: #FF1C1C (Lighter Red) — also the dark seed
- **Dark Mode Secondary**: #5B7BDB (Lighter Blue)

Seeding matters because widgets reach for roles nobody sets by hand
(`surfaceContainerHighest`, `onSurfaceVariant`); hand-writing four roles left
the other ~26 on Material's default palette, unrelated to these colours. One
`_base(ColorScheme)` builder produces both themes, so light and dark cannot
drift apart. Theme configuration is in `lib/ui/core/themes/app_theme.dart`.

The app follows the system setting until the user picks a theme in the settings;
`SettingsCubit` keeps the choice.

## 🌐 Localization

The app uses Flutter's built-in `gen_l10n` — no third-party dependency.

- Strings live in `lib/l10n/app_<locale>.arb`; `lib/l10n/app_en.arb` is the
  template and every resource in it needs an `@`-description
  (`required-resource-attributes: true` in `l10n.yaml`).
- Add a language by dropping in `app_<locale>.arb`. It is picked up
  automatically — `supportedLocales` is derived from the filenames, and the list
  in the settings from `supportedLocales`. iOS also wants it in
  `CFBundleLocalizations`, in `ios/Runner/Info.plist`.
- Generation runs on `flutter pub get`, `flutter run` and `flutter build`. It
  does **not** run on `flutter analyze`, which is why the generated Dart is
  committed: a fresh clone would otherwise be a wall of red in the IDE.
- Call sites use `AppLocalizations.of(context).key`. The getter is
  non-nullable, so no `!` is needed.
- The locale follows the device until the user picks a language in the settings.
- Errors are localized by type: `error.localizedMessage(l10n)`. The `message` of
  an `AppException` is for the logs.
- Pokémon types come from the API as English keys and are translated with one
  ICU `select` (`pokemonType`). Pokémon and ability names stay in English.

## 📋 Code Guidelines

1. **Warning-Free Code**: `dart analyze` reports zero issues — keep it there
2. **Explicit Types**: `always_specify_types` is on, in `lib/` and `test/` alike
3. **Formatting**: width is pinned to 80 in `analysis_options.yaml`; run `dart format .`
4. **Named Parameters**: prefer them for anything with more than one argument
5. **Const Constructors**: use `const` wherever possible
6. **Widget Keys**: add keys to widgets in lists
7. **State Management**: business logic in blocs, never in widgets
8. **Error Handling**: use the `AppException` hierarchy, never swallow errors
9. **Theme Usage**: always use theme colors instead of hardcoded values
10. **Comments explain *why***: if a comment restates the line below it, delete it

See [ARCHITECTURE.md](ARCHITECTURE.md) for the conventions behind these.


## 🎯 Performance Best Practices

1. **Widget Keys**: All list items have `ValueKey` for efficient updates
2. **Const Constructors**: Static widgets use `const` to avoid rebuilds
3. **Lazy Loading**: Infinite scroll loads data progressively
4. **Bounded Parallel Calls**: detail requests for a page run concurrently, capped at 6 in flight, with repeats served from an in-memory cache
5. **Cached Name Index**: search filters a once-fetched index instead of hitting the network per keystroke; the ~1350-entry parse runs off the UI isolate
6. **Scoped Rebuilds**: `BlocSelector` means toggling one favourite rebuilds one button, not the grid
7. **Image Caching**: `CachedNetworkImage` with `memCacheWidth`, so the 475×475 artwork decodes at the rendered size
8. **Debounced Search**: one request per pause in typing, not per keystroke — and superseded requests are cancelled at the transport with `CancelToken`

## 🐛 Debugging

### Network Logging
In debug mode, all network requests are logged as CURL commands. Check the console for detailed request/response information.

### State Logging
`AppBlocObserver` logs bloc lifecycle events — creation, events, state changes
— for every bloc and cubit at once. Those are debug-only; **errors are logged
in every build**, since a release that discards them reports nothing at all:
```
[T] SearchBloc created
[I] PokemonCubit: PokemonInitial -> PokemonLoading
[I] PokemonCubit: PokemonLoading -> PokemonSuccess
[D] FavoritesBloc <- FavoriteToggled(25)
```

### Flutter DevTools
Use Flutter DevTools for performance profiling, widget inspection, and debugging:
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

## 🔐 Security

- **Environment Values**: compiled into the app from the tracked `.env.*` files, so they are public by definition. A real secret stays on a server
- **Release Signing**: with your own key, read from a file that git ignores ([how](#signing-the-android-app))
- **R8 / ProGuard**: Enabled for release builds. `android/app/proguard-rules.pro`
  is intentionally comment-only — the platform defaults, the rules the Flutter
  Gradle plugin injects, and each plugin AAR's own consumer rules already cover
  this app

## 📱 Platform-Specific Configuration

### Android
- **Min SDK**: 24 (Android 7.0)
- **Compile / Target SDK**: 36
- **Package**: com.starter.mobile_app (namespace and applicationId aligned)
- **Build**: Gradle 9.5.0, AGP 9.3.1, NDK 28.2.13676358
- **Kotlin**: uses AGP 9's built-in Kotlin (`android.builtInKotlin=true`); the
  app module does not apply the Kotlin Gradle plugin
- Release build run on the Android 16 emulator; not yet on a physical device

### iOS
- **Deployment Target**: 15.0
- **Lifecycle**: UIScene (`UIApplicationSceneManifest` in `Info.plist`,
  `FlutterImplicitEngineDelegate` in `AppDelegate.swift`)
- **Plugins**: Swift Package Manager, no Podfile
- Built and launched on the iOS 26.5 simulator with Xcode 26.6; not yet on a
  physical device

## 🤝 Contributing

1. Follow the code guidelines above
2. Run `flutter analyze` before committing
3. Format code with `dart format .` (width is pinned to 80)
4. Ensure `flutter test` passes
5. Keep commits atomic and well-described

CI enforces 2–4 on every push and pull request, then builds both apps
(`.github/workflows/ci.yml`).

## 📄 License

This project is licensed under the [MIT License](LICENSE).

Pokémon names and artwork belong to Nintendo, Game Freak and The Pokémon Company;
the data comes from [PokéAPI](https://pokeapi.co).
