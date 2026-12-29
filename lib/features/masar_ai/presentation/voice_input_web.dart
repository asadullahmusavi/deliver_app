import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'browser_meter_web.dart';
import 'dictation.dart';

VoiceInput platformVoiceInput() => BrowserVoiceInput();

@JS('webkitSpeechRecognition')
extension type _WebKitRecognition._(web.SpeechRecognition _)
    implements web.SpeechRecognition {
  external factory _WebKitRecognition();
}

/// Read the browser's actual final flags. The plugin's web adapter marks
/// even complete phrases as partial, which stalls hands-free conversations.
class BrowserVoiceInput extends VoiceInput {
  web.SpeechRecognition? _current;
  final _levels = BrowserMeter();

  bool get _standard => web.window.hasProperty('SpeechRecognition'.toJS).toDart;

  @override
  Future<bool> prepare() async =>
      web.window.isSecureContext &&
      (_standard ||
          web.window.hasProperty('webkitSpeechRecognition'.toJS).toDart);

  @override
  Future<void> listen(String locale, ValueChanged<String> update) async {
    await cancel();
    final web.SpeechRecognition recognizer =
        _standard ? web.SpeechRecognition() : _WebKitRecognition();
    _current = recognizer;
    recognizer.lang = locale;
    recognizer.continuous = true;
    recognizer.interimResults = true;
    recognizer.onstart = ((web.Event _) {
      if (_current != recognizer) return;
      onListening?.call();
      _levels.start((v) => onLevel?.call(v));
    }).toJS;
    recognizer.onresult = ((web.SpeechRecognitionEvent event) {
      if (_current != recognizer) return;
      final parts = <String>[];
      var complete = true;
      for (var i = 0; i < event.results.length; i++) {
        final phrase = event.results.item(i);
        if (!phrase.isFinal) complete = false;
        if (phrase.length > 0) parts.add(phrase.item(0).transcript.trim());
      }
      final text = parts.join(' ').trim();
      if (text.isEmpty) return;
      update(text);
      if (complete) onFinal?.call();
    }).toJS;
    recognizer.onerror = ((web.SpeechRecognitionErrorEvent event) {
      if (_current != recognizer) return;
      _release();
      onError?.call(event.error);
    }).toJS;
    recognizer.onend = ((web.Event _) {
      if (_current != recognizer) return;
      _release();
      onDone?.call();
    }).toJS;
    try {
      recognizer.start();
    } catch (_) {
      _release();
      rethrow;
    }
  }

  void _release() {
    _current = null;
    _levels.stop();
  }

  @override
  Future<void> stop() async {
    _levels.stop();
    _current?.stop();
  }

  @override
  Future<void> cancel() async {
    final current = _current;
    _release();
    current?.abort();
  }

  @override
  void detach() {
    final current = _current;
    _release();
    current?.abort();
  }
}
