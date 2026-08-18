enum Environment { dev, staging, production }

extension EnvironmentX on Environment {
  String get key => switch (this) {
        Environment.dev => 'dev',
        Environment.staging => 'staging',
        Environment.production => 'production',
      };

  String get label => switch (this) {
        Environment.dev => 'DEV',
        Environment.staging => 'STAGING',
        Environment.production => 'PROD',
      };

  bool get showEnvironmentBanner => this != Environment.production;
}

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
    required this.paginationLimit,
    required this.searchDebounceMs,
  });

  final Environment environment;
  final String appName;
  final String apiBaseUrl;
  final int paginationLimit;
  final int searchDebounceMs;

  Duration get searchDebounce => Duration(milliseconds: searchDebounceMs);

  static const AppConfig devDefaults = AppConfig(
    environment: Environment.dev,
    appName: 'Posts Dev',
    apiBaseUrl: 'https://dummyjson.com',
    paginationLimit: 10,
    searchDebounceMs: 300,
  );

  static const AppConfig stagingDefaults = AppConfig(
    environment: Environment.staging,
    appName: 'Posts Staging',
    apiBaseUrl: 'https://dummyjson.com',
    paginationLimit: 15,
    searchDebounceMs: 500,
  );

  static const AppConfig productionDefaults = AppConfig(
    environment: Environment.production,
    appName: 'Posts',
    apiBaseUrl: 'https://dummyjson.com',
    paginationLimit: 20,
    searchDebounceMs: 800,
  );

  static AppConfig defaultsFor(Environment environment) =>
      switch (environment) {
        Environment.dev => devDefaults,
        Environment.staging => stagingDefaults,
        Environment.production => productionDefaults,
      };

  static Environment? parseEnvironment(String raw) =>
      switch (raw.trim().toLowerCase()) {
        'dev' || 'develop' || 'development' => Environment.dev,
        'staging' || 'stage' => Environment.staging,
        'prod' || 'production' => Environment.production,
        _ => null,
      };

  static AppConfig resolve({
    required String rawEnvironment,
    required Environment fallback,
    String? apiBaseUrl,
    int? paginationLimit,
    int? searchDebounceMs,
  }) {
    final environment = parseEnvironment(rawEnvironment) ?? fallback;
    final base = defaultsFor(environment);
    return base.copyWith(
      apiBaseUrl:
          (apiBaseUrl != null && apiBaseUrl.isNotEmpty) ? apiBaseUrl : null,
      paginationLimit: (paginationLimit != null && paginationLimit > 0)
          ? paginationLimit
          : null,
      searchDebounceMs: (searchDebounceMs != null && searchDebounceMs >= 0)
          ? searchDebounceMs
          : null,
    );
  }

  factory AppConfig.fromEnvironment({Environment fallback = Environment.dev}) {
    const rawEnvironment = String.fromEnvironment('ENVIRONMENT');
    const hasBaseUrl = bool.hasEnvironment('API_BASE_URL');
    const baseUrl = String.fromEnvironment('API_BASE_URL');
    const hasLimit = bool.hasEnvironment('PAGINATION_LIMIT');
    const limit = int.fromEnvironment('PAGINATION_LIMIT');
    const hasDebounce = bool.hasEnvironment('SEARCH_DEBOUNCE_MS');
    const debounce =
        int.fromEnvironment('SEARCH_DEBOUNCE_MS', defaultValue: -1);

    return resolve(
      rawEnvironment: rawEnvironment,
      fallback: fallback,
      apiBaseUrl: hasBaseUrl ? baseUrl : null,
      paginationLimit: hasLimit ? limit : null,
      searchDebounceMs: hasDebounce ? debounce : null,
    );
  }

  AppConfig copyWith({
    Environment? environment,
    String? appName,
    String? apiBaseUrl,
    int? paginationLimit,
    int? searchDebounceMs,
  }) {
    return AppConfig(
      environment: environment ?? this.environment,
      appName: appName ?? this.appName,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      paginationLimit: paginationLimit ?? this.paginationLimit,
      searchDebounceMs: searchDebounceMs ?? this.searchDebounceMs,
    );
  }

  @override
  String toString() =>
      'AppConfig(${environment.key}, $apiBaseUrl, limit: $paginationLimit, '
      'debounce: ${searchDebounceMs}ms)';
}
