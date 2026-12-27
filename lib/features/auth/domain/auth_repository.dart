typedef OtpChallenge = ({String id, int resendAfter});

abstract class AuthRepository {
  bool get canRegister;

  Future<OtpChallenge> requestOtp(String phone);

  Future<void> verifyOtp(String challengeId, String code);

  Future<String> login({
    required String identifier,
    required String password,
  });

  /// A successful registration can require a separate sign-in.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> logout({bool revoke = true});

  Future<String?> readToken();

  Future<bool> isAuthenticated();
}
