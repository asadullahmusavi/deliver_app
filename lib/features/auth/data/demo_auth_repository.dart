import '../../../core/error/app_exception.dart';
import '../domain/auth_repository.dart';

/// Public sample details. This repository cannot issue or store an API token.
class DemoAuthRepository implements AuthRepository {
  static const username = 'test';
  static const password = 'test123';
  bool _active = false;

  @override
  bool get canRegister => false;

  @override
  Future<OtpChallenge> requestOtp(String phone) async {
    throw const AppException(message: 'Phone sign-in requires a live API');
  }

  @override
  Future<void> verifyOtp(String challengeId, String code) async {
    throw const AppException(message: 'Phone sign-in requires a live API');
  }

  @override
  Future<String> login(
      {required String identifier, required String password}) async {
    if (identifier.trim() != username ||
        password != DemoAuthRepository.password) {
      throw const AppException(message: 'Invalid demo details');
    }
    _active = true;
    return '';
  }

  @override
  Future<RegistrationResult> register(
      {required String name,
      required String phone,
      required String locale,
      Map<String, dynamic>? merchant,
      required String email,
      required String password}) async {
    throw const AppException(message: 'Registration requires a live API');
  }

  @override
  Future<bool> isAuthenticated() async => _active;

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> logout({bool revoke = true}) async {
    _active = false;
  }
}
