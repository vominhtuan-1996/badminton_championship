enum Flavor { development, staging, production }

class FlavorConfig {
  static late Flavor _flavor;
  static late FlavorValues _values;

  static Flavor get flavor => _flavor;
  static FlavorValues get values => _values;

  static void setup(Flavor flavor) {
    _flavor = flavor;
    _values = _flavorValues[flavor]!;
  }

  static String get appName => _values.appName;
  static String get appVersion => _values.appVersion;
  static String get backendApiUrl => _values.backendApiUrl;
  static int get backendApiTimeout => _values.backendApiTimeout;
  static String get supabaseUrl => _values.supabaseUrl;
  static String get supabaseAnonKey => _values.supabaseAnonKey;
  static bool get enableDebugLogging => _values.enableDebugLogging;
  static bool get enableAnalytics => _values.enableAnalytics;
  static Map<String, bool> get featureFlags => _values.featureFlags;

  static bool isFeatureEnabled(String feature) => featureFlags[feature] ?? false;
}

class FlavorValues {
  final String appName;
  final String appVersion;
  final String backendApiUrl;
  final int backendApiTimeout;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final bool enableDebugLogging;
  final bool enableAnalytics;
  final Map<String, bool> featureFlags;

  const FlavorValues({
    required this.appName,
    required this.appVersion,
    required this.backendApiUrl,
    required this.backendApiTimeout,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.enableDebugLogging,
    required this.enableAnalytics,
    required this.featureFlags,
  });
}

const _flavorValues = {
  Flavor.development: FlavorValues(
    appName: 'Badminton Championship Dev',
    appVersion: '1.0.0+1',
    backendApiUrl: 'http://localhost:8080',
    backendApiTimeout: 30,
    supabaseUrl: 'https://dev-project.supabase.co',
    supabaseAnonKey: 'dev_anon_key_here',
    enableDebugLogging: true,
    enableAnalytics: false,
    featureFlags: {
      'tournaments': true,
      'players': true,
      'matches': true,
      'schedule': true,
    },
  ),
  Flavor.staging: FlavorValues(
    appName: 'Badminton Championship Staging',
    appVersion: '1.0.0+1',
    backendApiUrl: 'https://staging-api.badminton-championship.com',
    backendApiTimeout: 30,
    supabaseUrl: 'https://staging-project.supabase.co',
    supabaseAnonKey: 'staging_anon_key_here',
    enableDebugLogging: true,
    enableAnalytics: true,
    featureFlags: {
      'tournaments': true,
      'players': true,
      'matches': true,
      'schedule': true,
    },
  ),
  Flavor.production: FlavorValues(
    appName: 'Badminton Championship',
    appVersion: '1.0.0+1',
    backendApiUrl: 'https://api.badminton-championship.com',
    backendApiTimeout: 30,
    supabaseUrl: 'https://prod-project.supabase.co',
    supabaseAnonKey: 'prod_anon_key_here',
    enableDebugLogging: false,
    enableAnalytics: true,
    featureFlags: {
      'tournaments': true,
      'players': true,
      'matches': true,
      'schedule': true,
    },
  ),
};
