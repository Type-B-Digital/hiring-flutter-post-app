enum Environment { dev, staging, prod }

class AppConfig {
  final String apiBaseUrl;
  final int paginationLimit;
  final int searchBounceMS;
  final Environment environment;

  const AppConfig({
    required this.apiBaseUrl,
    required this.paginationLimit,
    required this.searchBounceMS,
    required this.environment,
  });

  static AppConfig fromEnvironment() {
    const envString = String.fromEnvironment('ENV', defaultValue: 'dev');
    final environment = _parseEnvironment(envString);

    const apiBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://dummyjson.com',
    );

    final int defaultLimit = switch (environment) {
      Environment.dev => 10,
      Environment.staging => 15,
      Environment.prod => 20,
    };

    final int defaultDebounce = switch (environment) {
      Environment.dev => 300,
      Environment.staging => 500,
      Environment.prod => 800,
    };

    final paginationLimit = int.fromEnvironment(
      'PAGINATION_LIMIT',
      defaultValue: defaultLimit,
    );

    final searchBounceMs = int.fromEnvironment(
      'SEARCH_DEBOUNCE_MS',
      defaultValue: defaultDebounce,
    );

    return AppConfig(
      apiBaseUrl: apiBaseUrl,
      paginationLimit: paginationLimit,
      searchBounceMS: searchBounceMs,
      environment: environment,
    );
  }

  static Environment _parseEnvironment(String env) {
    switch (env.toLowerCase()) {
      case 'dev':
        return Environment.dev;
      case 'staging':
        return Environment.staging;
      case 'prod':
        return Environment.prod;
      default:
        return Environment.dev;
    }
  }

  String get environmentName => switch (environment) {
    Environment.dev => 'Development',
    Environment.staging => 'Staging',
    Environment.prod => 'Production',
  };
}
