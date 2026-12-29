import 'dart:io';

import 'package:flutter/services.dart';

/// Other platforms fall back to copying the invitation in the dialog.
Future<bool> shareInvite(String message) async {
  if (!Platform.isAndroid) return false;
  try {
    return await const MethodChannel('masar/share')
            .invokeMethod<bool>('invite', message) ??
        false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
