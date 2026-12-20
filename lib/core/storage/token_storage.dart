import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _bearerTokenKey = 'treends_masar_bearer_token';
  final FlutterSecureStorage _storage;

  Future<String?> readToken() async {
    return _storage.read(key: _bearerTokenKey);
  }

  Future<void> writeToken(String token) async {
    await _storage.write(key: _bearerTokenKey, value: token);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: _bearerTokenKey);
  }
}