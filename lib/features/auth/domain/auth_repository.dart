typedef OtpChallenge = ({String id, int resendAfter});

typedef RegistrationResult = ({bool signedIn, bool merchantPending});

abstract class AuthRepository {
  bool get canRegister;

  Future<OtpChallenge> requestOtp(String phone);

  Future<void> verifyOtp(String challengeId, String code);

  Future<String> login({
    required String identifier,
    required String password,
  });

  /// A successful registration can require a separate sign-in.
  Future<RegistrationResult> register({
    required String phone,
    required String locale,
    Map<String, dynamic>? merchant,
    required String name,
    required String email,
    required String password,
  });

  Future<void> logout({bool revoke = true});

  Future<String?> readToken();

  Future<bool> isAuthenticated();
}
