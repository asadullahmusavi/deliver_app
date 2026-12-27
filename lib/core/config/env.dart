class AppEnv {
  const AppEnv._();

  static const hostedApi = 'https://api.mshwaar.cloud/api/v1/masar';
  static const String apiBaseUrl = bool.fromEnvironment('MASAR_DEMO')
      ? ''
      : String.fromEnvironment('API_BASE_URL', defaultValue: hostedApi);
  static const hosted = apiBaseUrl == hostedApi;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const bool demo = apiBaseUrl == '';
  static String get endpointLabel {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || uri.host.isEmpty) return 'API ?';
    return 'API · ${uri.host}${uri.hasPort ? ":${uri.port}" : ""}';
  }

  // A public HTTPS Worker origin only. Credentials stay on Cloudflare.
  static const chatUrl = String.fromEnvironment('MASAR_AI_URL');
  static const cloudChat = chatUrl != '';
  static const phoneLogin =
      !demo && bool.fromEnvironment('MASAR_PHONE_LOGIN', defaultValue: hosted);
  static const apiChat =
      !demo && !cloudChat && bool.fromEnvironment('MASAR_API_CHAT');
  static const useChat = demo || cloudChat || apiChat;
}
