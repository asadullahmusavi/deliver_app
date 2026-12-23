abstract class AuthRepository {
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

  Future<void> logout();

  Future<String?> readToken();

  Future<bool> isAuthenticated();
}
