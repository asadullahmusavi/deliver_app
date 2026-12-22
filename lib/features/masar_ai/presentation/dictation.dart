import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'browser_meter.dart'
    if (dart.library.js_interop) 'browser_meter_web.dart';

/// The plugin keeps its initial callbacks for the lifetime of the app.
/// Route status and errors only to the current composer.
class VoiceInput {
  static final _speech = SpeechToText();
  static VoiceInput? _owner;

  void Function(String)? onError;
  final _meter = BrowserMeter();
  ValueChanged<double>? onLevel;
  VoidCallback? onDone;
  VoidCallback? onListening;

  Future<bool> prepare() async {
    _owner = this;
    return _speech.initialize(
      options: [SpeechToText.androidNoBluetooth],
      onError: (error) => _owner?.onError?.call(error.errorMsg),
      onStatus: (status) {
        if (status == SpeechToText.listeningStatus) {
          final owner = _owner;
          if (owner == null) return;
          owner._meter.start((level) => owner.onLevel?.call(level));
          owner.onListening?.call();
        }
        if (status == SpeechToText.doneStatus) _owner?.onDone?.call();
      },
    );
  }

  Future<void> listen(String locale, ValueChanged<String> update) async {
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: locale,
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 5),
      ),
      onSoundLevelChange: (db) =>
          onLevel?.call(((db + 2) / 14).clamp(0.0, 1.0).toDouble()),
      onResult: (result) => update(result.recognizedWords),
    );
  }

  Future<void> stop() {
    _meter.stop();
    return _speech.stop();
  }

  Future<void> cancel() async {
    _meter.stop();
    if (_owner != this) return;
    _owner = null;
    await _speech.cancel();
  }

  void detach() {
    _meter.stop();
    if (_owner == this) _owner = null;
  }
}

enum MicState { idle, starting, listening, stopping }

class Dictation extends ChangeNotifier {
  Dictation(this.input, this.voice) {
    input.addListener(_clearProblem);
  }

  void _clearProblem() {
    if (problem == null) return;
    problem = null;
    notifyListeners();
  }

  final VoiceInput voice;
  final TextEditingController input;
  MicState state = MicState.idle;
  String? problem;
  bool get active => state != MicState.idle;
  Timer? _timeout;
  int _session = 0;
  bool? arabic;
  TextEditingValue _before = TextEditingValue.empty;
  final holdHint = ValueNotifier<String?>(null);
  final levels = ValueNotifier<List<double>>(const []);
  DateTime? startedAt;

  // Only the explicit discard gesture rolls back a pre-existing typed draft.
  void discard() {
    if (!active) return;
    cancel();
    input.value = _before;
  }

  Future<void> start(bool useArabic) async {
    if (active) return;
    arabic = useArabic;
    final session = ++_session;
    _before = input.value;
    final original = input.text;
    startedAt = null;
    levels.value = const [];
    voice.onLevel = (value) {
      if (session != _session ||
          state != MicState.listening ||
          !value.isFinite) {
        return;
      }
      final history = levels.value;
      levels.value = [...history.skip(history.length >= 72 ? 1 : 0), value];
    };
    state = MicState.starting;
    problem = null;
    notifyListeners();
    voice.onListening = () {
      if (session != _session || state != MicState.starting) return;
      startedAt = DateTime.now();
      state = MicState.listening;
      notifyListeners();
    };
    voice.onError = (code) {
      if (session != _session) return;
      final message = switch (code) {
        'error_permission' ||
        'error_not_allowed' ||
        'not-allowed' ||
        'error_insufficient_permissions' =>
          'voice_permission',
        'error_no_match' ||
        'error_speech_timeout' ||
        'no-speech' =>
          'voice_empty',
        _ => 'voice_unavailable',
      };
      _finish(message);
    };
    voice.onDone = () {
      if (session == _session) {
        _finish(input.text == original ? 'voice_empty' : null);
      }
    };
    _timeout = Timer(const Duration(seconds: 75), cancel);
    try {
      final ready = await voice.prepare();
      if (session != _session) return;
      if (!ready) {
        _finish('voice_access');
        return;
      }
      await voice.listen(useArabic ? 'ar-OM' : 'en-US', (words) {
        if (session != _session || words.trim().isEmpty) return;
        // Each partial is a replacement hypothesis, not a new message.
        final text = [original.trimRight(), words.trim()]
            .where((s) => s.isNotEmpty)
            .join(' ');
        input.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length));
      });
    } catch (_) {
      if (session == _session) _finish('voice_unavailable');
    }
  }

  Future<void> stop() async {
    if (state == MicState.starting) {
      cancel();
      return;
    }
    if (state != MicState.listening) return;
    final session = _session;
    state = MicState.stopping;
    notifyListeners();
    // Some recognizers deliver one last correction after stop returns.
    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: 2), cancel);
    try {
      await voice.stop();
    } catch (_) {
      if (session == _session) cancel();
    }
  }

  void _finish(String? error) {
    _session++;
    _timeout?.cancel();
    voice.detach();
    holdHint.value = null;
    state = MicState.idle;
    problem = error;
    notifyListeners();
  }

  void cancel() {
    if (!active) return;
    unawaited(voice.cancel().catchError((Object _) {}));
    _finish(null);
  }

  @override
  void dispose() {
    _session++;
    _timeout?.cancel();
    if (active) unawaited(voice.cancel().catchError((Object _) {}));
    voice.detach();
    levels.dispose();
    holdHint.dispose();
    input.removeListener(_clearProblem);
    super.dispose();
  }
}
