import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/utils/oman_phone.dart';
import '../../account/data/push_session.dart';
import '../domain/auth_repository.dart';
import 'account_access.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _apiClient = apiClient,
        _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;
  AccountAccess get access => AccountAccess(_apiClient);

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

    return _saveSession(payload);
  }

  @override
  Future<OtpChallenge> requestOtp(String phone) async {
    if (!RegExp(r'^\+968[0-9]{8}$').hasMatch(phone)) {
      throw const AppException(message: 'Expected an Omani phone number');
    }
    final payload = await _apiClient
        .postJson(ApiEndpoints.requestOtp, data: {'phone': phone});
    final id = payload['challenge_id'];
    final delay = payload['resend_after'];
    if (id is! String || id.trim().isEmpty || delay is! int || delay < 0) {
      throw const AppException(message: 'Invalid verification challenge');
    }
    return (id: id, resendAfter: delay);
  }

  @override
  Future<void> verifyOtp(String challengeId, String code) async {
    if (challengeId.trim().isEmpty || !RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      throw const AppException(message: 'Invalid verification details');
    }
    final payload = await _apiClient.postJson(ApiEndpoints.verifyOtp,
        data: {'challenge_id': challengeId, 'code': code});
    await _saveSession(payload);
  }

  Future<String> _saveSession(Map<String, dynamic> payload) async {
    final token = _token(payload);
    if (token == null) {
      throw const AppException(
          message: 'Missing session', code: 'missing_token');
    }
    await _storeToken(token);
    return token;
  }

  Future<void> _storeToken(String token) async {
    try {
      await _tokenStorage.writeToken(token);
    } catch (_) {
      throw const AppException(
          message: 'Unable to save session', code: 'session_storage');
    }
  }

  // Only display signup for a configured relative route on the portal API.
  static final _registrationPath =
      RegExp(r'^/[a-zA-Z0-9_-]+(/[a-zA-Z0-9_-]+)*$');

  @override
  bool get canRegister => _registrationPath.hasMatch(ApiEndpoints.register);

  @override
  Future<RegistrationResult> register({
    required String phone,
    required String locale,
    Map<String, dynamic>? merchant,
    required String name,
    required String email,
    required String password,
  }) async {
    if (!canRegister) {
      throw const AppException(message: 'Registration unavailable');
    }
    final payload = await _apiClient.postJson(ApiEndpoints.register, data: {
      'name': name.trim(),
      'phone': OmanPhone.international(phone),
      'locale': locale,
      if (merchant != null) 'merchant': merchant,
      'email': email.trim(),
      'password': password,
      'password_confirmation': password,
    });
    final token = _token(payload);
    if (token != null) {
      await _storeToken(token);
    } else if (payload['success'] != true && payload['user'] is! Map) {
      throw const AppException(message: 'Unrecognized registration response');
    }
    // Older servers may accept the account while ignoring the application.
    return (
      signedIn: token != null,
      merchantPending:
          merchant != null && payload['merchant_status'] == 'pending',
    );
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
  Future<void> logout({bool revoke = true}) async {
    await PushSession.signOut(_apiClient);
    if (revoke) {
      try {
        await _apiClient.postJson(ApiEndpoints.logout);
      } on AppException {
        // Local sign-out must still work offline or after token expiry.
      }
    }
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
