import '../../../core/config/env.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _apiClient = apiClient,
        _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  @override
  Future<String> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final Map<String, dynamic> payload = await _apiClient.postJson(
        ApiEndpoints.login,
        data: <String, dynamic>{
          'identifier': identifier.trim(),
          'password': password,
        },
      );

      final Object? rawToken = payload['token'] ?? payload['access_token'];
      final String token = rawToken?.toString().trim() ?? '';
      if (token.isEmpty) {
        throw const AppException(
          message: 'Authentication response missing token',
          code: 'missing_token',
        );
      }

      await _tokenStorage.writeToken(token);
      return token;
    } on AppException {
      if (!AppEnv.useDemoFallback) {
        rethrow;
      }
      const String demoToken = 'demo_masar_session_token';
      await _tokenStorage.writeToken(demoToken);
      return demoToken;
    }
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }

  @override
  Future<String?> readToken() async {
    return _tokenStorage.readToken();
  }

  @override
  Future<bool> isAuthenticated() async {
    final String? token = await _tokenStorage.readToken();
    return token != null && token.trim().isNotEmpty;
  }
}