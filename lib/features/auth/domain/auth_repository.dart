abstract class AuthRepository {
  Future<String> login({
    required String identifier,
    required String password,
  });

  Future<void> logout();

  Future<String?> readToken();

  Future<bool> isAuthenticated();
}