import 'package:flutter/foundation.dart';
import '../domain/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);
  final AuthRepository _repository;

  bool restoring = true;
  bool busy = false;
  bool isAuthenticated = false;
  bool failed = false;
  bool _disposed = false;

  Future<void> _update(Future<bool> Function() action) async {
    if (busy) return;
    busy = true;
    failed = false;
    notifyListeners();
    try {
      isAuthenticated = await action();
    } on Exception {
      failed = true;
    } finally {
      restoring = false;
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> restoreSession() => _update(_repository.isAuthenticated);

  Future<void> login(String identifier, String password) => _update(() async {
    await _repository.login(identifier: identifier, password: password);
    return true;
  });

  Future<void> expire() {
    isAuthenticated = false;
    return logout();
  }

  Future<void> logout() => _update(() async {
    await _repository.logout();
    return false;
  });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
