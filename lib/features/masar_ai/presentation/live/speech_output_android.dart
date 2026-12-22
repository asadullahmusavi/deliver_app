import 'package:flutter/services.dart';

/// The Android handler returns only after the last audio buffer has played.
class SpeechOutput {
  const SpeechOutput();
  static const _channel = MethodChannel('masar/speech');

  Future<bool> speak(String text, {required bool arabic}) async =>
    await _channel.invokeMethod<bool>('speak', {'text':text, 'arabic':arabic}) ?? false;

  Future<void> stop() => _channel.invokeMethod<void>('stop');
}
