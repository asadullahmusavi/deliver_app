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
    final Map<String, dynamic> payload = await _apiClient.postJson(
      ApiEndpoints.login,
      data: <String, dynamic>{
        'email_or_username': identifier.trim(),
        'password': password,
      },
    );

    final token = _token(payload);
    if (token == null) {
      throw const AppException(
          message: 'Missing session', code: 'missing_token');
    }
    await _tokenStorage.writeToken(token);
    return token;
  }

  @override
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final path = ApiEndpoints.register;
    // Only allow a relative route on the portal API.
    if (!RegExp(r'^/[a-zA-Z0-9_-]+(/[a-zA-Z0-9_-]+)*$').hasMatch(path)) {
      throw const AppException(message: 'Registration unavailable');
    }
    final payload = await _apiClient.postJson(path, data: {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'password_confirmation': password,
    });
    final token = _token(payload);
    if (token == null) {
      if (payload['success'] == true || payload['user'] is Map) return false;
      throw const AppException(message: 'Unrecognized registration response');
    }
    await _tokenStorage.writeToken(token);
    return true;
  }

  String? _token(Map<String, dynamic> payload) {
    if (payload['success'] == false || payload['status'] == false) {
      throw const AppException(message: 'Authentication rejected');
    }
    for (final source in [payload, payload['data']]) {
      if (source is! Map) continue;
      for (final key in ['token', 'access_token']) {
        final value = source[key];
        if (value is String &&
            value.trim().isNotEmpty &&
            value.trim() != 'demo_masar_session_token') {
          return value.trim();
        }
      }
    }
    return null;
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
    return token != null &&
        token != 'demo_masar_session_token' &&
        token.trim().isNotEmpty;
  }
}
