import 'package:web/web.dart' as web;

/// An opaque idempotency key is not an access token. Keep just this key in
/// origin-scoped storage, even on browsers without WebCrypto. A lookup needs
/// a signed-in session and the server checks ownership.
const bookingReferences = WebBookingReferences();

class WebBookingReferences {
  const WebBookingReferences();

  Future<String?> read({required String key}) async {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      throw UnsupportedError('Local storage unavailable');
    }
  }

  Future<void> write({required String key, required String value}) async {
    try {
      web.window.localStorage.setItem(key, value);
    } catch (_) {
      throw const FormatException('Cannot store booking reference');
    }
  }

  Future<void> delete({required String key}) async {
    try {
      web.window.localStorage.removeItem(key);
    } catch (_) {
      throw const FormatException('Cannot clear booking reference');
    }
  }
}
