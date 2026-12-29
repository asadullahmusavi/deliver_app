import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/env.dart';
import 'device_storage.dart';
import 'session_platform.dart'
    if (dart.library.js_interop) 'session_platform_web.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? deviceStorage;

  // Legacy tokens have no recorded destination. Never forward one to a new API.
  static final String _bearerTokenKey =
      'treends_masar_bearer_token_${base64Url.encode(utf8.encode(AppEnv.apiBaseUrl))}';
  final FlutterSecureStorage _storage;
  String? _memoryToken;

  Future<String?> readToken() async {
    if (useMemorySession) return _memoryToken;
    return _storage.read(key: _bearerTokenKey);
  }

  Future<void> writeToken(String token) async {
    if (useMemorySession) {
      _memoryToken = token;
      return;
    }
    await _storage.write(key: _bearerTokenKey, value: token);
  }

  Future<void> clearToken() async {
    if (useMemorySession) {
      _memoryToken = null;
      return;
    }
    await _storage.delete(key: _bearerTokenKey);
  }
}
