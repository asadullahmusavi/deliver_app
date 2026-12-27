import 'package:web/web.dart' as web;

// Web Crypto is unavailable on a plain HTTP LAN origin. Only the UI language
// may be persisted here. Keep bearer tokens in the current app instance.
bool get useMemorySession => !web.window.isSecureContext;
String? readLanLanguage(String key) => web.window.localStorage.getItem(key);
void writeLanLanguage(String key, String code) =>
    web.window.localStorage.setItem(key, code);
