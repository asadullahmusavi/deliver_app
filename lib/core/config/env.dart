import 'package:flutter/foundation.dart';

class AppEnv {
  const AppEnv._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const bool demo = apiBaseUrl == '';

  // Never route authenticated portal data to the developer's local model.
  static const bool localChat = demo &&
      kDebugMode &&
      bool.fromEnvironment('MASAR_LOCAL_AI', defaultValue: true);
}
