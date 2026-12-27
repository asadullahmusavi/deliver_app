import 'package:flutter/foundation.dart';

class LoadState<T> extends ChangeNotifier {
  T? data;
  bool busy = false;
  bool failed = false;
  bool _disposed = false;

  Future<void> run(Future<T> Function() request, {bool keepData = false}) async {
    if (busy || _disposed) return;
    busy = true;
    failed = false;
    if (!keepData) data = null;
    notifyListeners();
    try {
      data = await request();
    } on Exception {
      failed = true;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
