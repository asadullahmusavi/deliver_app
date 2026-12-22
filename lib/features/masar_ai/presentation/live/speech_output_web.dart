import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Keep ownership of the current utterance. Chrome can dispatch an old
/// cancellation after a newer reply has already started.
class SpeechOutput {
  Completer<bool>? _pending;
  web.SpeechSynthesisUtterance? _utterance;

  Future<bool> speak(String text, {required bool arabic}) async {
    final synth = web.window.speechSynthesis;
    final result = _pending = Completer<bool>();
    final preferred =
        arabic ? ['ar-OM', 'ar-SA', 'ar-AE', 'ar-EG'] : ['en-US', 'en-GB'];
    final voices = synth.getVoices().toDart;
    final language = arabic ? 'ar' : 'en';
    web.SpeechSynthesisVoice? voice;
    for (final locale in preferred) {
      voice = voices
          .where((v) =>
              v.lang.replaceAll('_', '-').toLowerCase() == locale.toLowerCase())
          .firstOrNull;
      if (voice != null) break;
    }
    voice ??= voices
        .where(
            (v) => v.lang.toLowerCase().split(RegExp('[-_]')).first == language)
        .firstOrNull;
    final utterance = _utterance = web.SpeechSynthesisUtterance(text);
    utterance.lang = voice?.lang ?? preferred.first;
    if (voice != null) utterance.voice = voice;
    utterance.rate = .99;
    utterance.onend = ((web.Event _) {
      _finish(result, true);
    }).toJS;
    utterance.onerror = ((web.Event _) {
      _finish(result, false);
    }).toJS;
    synth.speak(utterance);
    return result.future;
  }

  void _finish(Completer<bool> result, bool success) {
    if (result != _pending) return;
    _utterance?.onend = null;
    _utterance?.onerror = null;
    _utterance = null;
    _pending = null;
    result.complete(success);
  }

  Future<void> stop() async {
    final result = _pending;
    if (result == null) return;
    _finish(result, false);
    web.window.speechSynthesis.cancel();
  }
}
