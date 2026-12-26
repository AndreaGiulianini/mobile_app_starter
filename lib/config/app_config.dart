enum Environment { development, staging, production }

/// The values that change with the environment are read when the app is built:
///
/// `flutter run --dart-define-from-file=.env.staging`
///
/// Without a file the defaults below apply, which are those of `.env.dev`.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://pokeapi.co/api/v2',
  );

  /// A name that is not an [Environment] throws: running as development by
  /// mistake would be harder to notice.
  static final Environment environment = Environment.values.byName(
    const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development'),
  );

  /// Timeouts for the shared Dio instance. Dio's default is no timeout at
  /// all, which on a half-open connection means hanging for minutes.
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);

  /// Page size for the paginated list and for search hydration.
  static const int pageSize = 20;

  /// Large enough to fetch the entire name index (~1350 entries) in one
  /// request.
  static const int nameIndexLimit = 100000;
}
