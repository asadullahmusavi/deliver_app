class AppEnv {
  const AppEnv._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const bool demo = apiBaseUrl == '';

  // A public HTTPS Worker origin only. Credentials stay on Cloudflare.
  static const chatUrl = String.fromEnvironment('MASAR_AI_URL');
  static const cloudChat = chatUrl != '';
  static const useChat = demo || cloudChat;
}
