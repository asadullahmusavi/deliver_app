import 'package:flutter/foundation.dart';
import '../../../core/error/app_exception.dart';
import '../domain/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);
  final AuthRepository _repository;

  bool restoring = true;
  bool busy = false;
  bool isAuthenticated = false;
  bool failed = false;
  String? failureKey;
  bool _disposed = false;

  Future<void> _update(Future<bool> Function() action) async {
    if (busy) return;
    busy = true;
    failed = false;
    failureKey = null;
    notifyListeners();
    try {
      isAuthenticated = await action();
    } on AppException catch (error) {
      failed = true;
      failureKey = _failureKey(error);
    } on Exception {
      failed = true;
    } finally {
      restoring = false;
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  // Only expose translated messages. Laravel may include private details
  // in a debug response, even for a request that never reached the controller.
  String? _failureKey(AppException error) => switch (error.statusCode) {
        401 => 'auth_credentials',
        403 => 'auth_denied',
        404 || 405 || 419 => 'auth_endpoint',
        429 => 'auth_throttled',
        408 || 504 => 'auth_timeout',
        int status when status >= 500 => 'auth_server',
        _ => switch (error.code) {
            'connectionTimeout' ||
            'sendTimeout' ||
            'receiveTimeout' =>
              'auth_timeout',
            'connectionError' || 'badCertificate' => 'auth_connection',
            'missing_token' => 'auth_response',
            'session_storage' => 'auth_storage',
            _ => null,
          }
      };

  Future<void> restoreSession() => _update(_repository.isAuthenticated);

  Future<void> login(String identifier, String password) => _update(() async {
        await _repository.login(identifier: identifier, password: password);
        return true;
      });

  Future<OtpChallenge?> requestOtp(String phone) async {
    OtpChallenge? challenge;
    await _update(() async {
      challenge = await _repository.requestOtp(phone);
      return false;
    });
    return challenge;
  }

  Future<void> verifyOtp(String challengeId, String code) => _update(() async {
        await _repository.verifyOtp(challengeId, code);
        return true;
      });

  Future<void> register(String name, String email, String password) =>
      _update(() => _repository.register(
            name: name,
            email: email,
            password: password,
          ));

  Future<void> expire() {
    isAuthenticated = false;
    return logout(revoke: false);
  }

  Future<void> logout({bool revoke = true}) => _update(() async {
        await _repository.logout(revoke: revoke);
        return false;
      });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
