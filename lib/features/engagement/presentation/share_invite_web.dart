import 'dart:js_interop';

import 'package:web/web.dart' as web;

@JS('navigator.share')
external JSFunction? get _nativeShare;

Future<bool> shareInvite(String message) async {
  if (_nativeShare == null) return false;
  try {
    await web.window.navigator.share(web.ShareData(text: message)).toDart;
    return true;
  } catch (error) {
    // Dismissing the share sheet should leave the clipboard alone.
    final value = error as JSAny;
    return value.isA<web.DOMException>() &&
        (value as web.DOMException).name == 'AbortError';
  }
}
