class AppEnv {
  const AppEnv._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.treends-masar.example/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const bool useDemoFallback = bool.fromEnvironment(
    'USE_DEMO_FALLBACK',
    defaultValue: true,
  );
}