import 'package:flutter/services.dart';

/// Android system effects follow the device's sound policy.
Future<void> playCue(String cue) async {
  try {
    await const MethodChannel('masar/voice').invokeMethod<void>(cue);
  } on MissingPluginException {
    // Voice is still usable on platforms without a sound adapter.
  } on PlatformException {
    // A muted or unavailable speaker must never interrupt speech.
  }
}
