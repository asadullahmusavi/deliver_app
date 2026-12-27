import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

import 'voice_cues.dart' if (dart.library.js_interop) 'voice_cues_web.dart';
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
  VoidCallback? onSegment;
  VoidCallback? onFinal;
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
          owner._meter.stop();
          owner._meter.start((level) => owner.onLevel?.call(level));
          owner.onListening?.call();
        }
        if (status == SpeechToText.doneStatus) _owner?.onDone?.call();
      },
    );
  }

  List<String>? _supported;

  Future<List<String>> locales() async {
    if (kIsWeb) return const [];
    if (_supported != null) return _supported!;
    try {
      final available =
          await _speech.locales().timeout(const Duration(seconds: 2));
      return _supported = available.map((l) => l.localeId).toList();
    } catch (_) {
      // Some recognizers can listen but cannot enumerate language packs.
      return const [];
    }
  }

  Future<void> listen(String locale, ValueChanged<String> update) async {
    final commit = onSegment;
    final finalized = onFinal;
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: locale,
        partialResults: true,
        contextualPhrases: locale.startsWith('ar')
            ? const [
                'مسقط',
                'بوشر',
                'السيب',
                'صلالة',
                'نزوى',
                'صحار',
                'القرم',
                'صور',
                'العامرات',
                'المعبيلة',
                'الاستلام من الفرع',
                'التوصيل للمنزل',
                'الدفع عند الاستلام',
                'ريال عماني'
              ]
            : const [
                'Muscat',
                'Bawshar',
                'Seeb',
                'Salalah',
                'Nizwa',
                'Sohar',
                'Al Qurum',
                'Sur',
                'Al Amerat',
                'Al Maabilah',
                'branch pickup',
                'home delivery',
                'Omani rials'
              ],
        cancelOnError: true,
        listenMode: ListenMode.dictation,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 5),
      ),
      onSoundLevelChange: (db) =>
          onLevel?.call(((db + 2) / 14).clamp(0.0, 1.0).toDouble()),
      onResult: (result) {
        if (result.recognizedWords.trim().isEmpty) return;
        update(result.recognizedWords);
        if (result.resultTypeValue == ResultType.intermediate) {
          commit?.call();
        } else if (result.finalResult) {
          finalized?.call();
        }
      },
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

/// Choose a matching installed dialect before trying regional fallbacks.
/// Never silently fall back to English for an Arabic request.
List<String> speechLocales(bool arabic, List<String> supported) {
  final language = arabic ? 'ar' : 'en';
  final preferred =
      arabic ? ['ar-OM', 'ar-SA', 'ar-AE', 'ar-EG'] : ['en-US', 'en-GB'];
  final available = supported
      .map((id) => id.replaceAll('_', '-'))
      .where((id) => id.split('-').first == language)
      .toSet();
  return {...preferred.where(available.contains), ...available, ...preferred}
      .toList();
}

class Dictation extends ChangeNotifier {
  Dictation(this.input, this.voice, {this.conversation = false}) {
    input.addListener(_clearProblem);
  }

  final VoiceInput voice;
  final bool conversation;
  final TextEditingController input;
  final holdHint = ValueNotifier<String?>(null);
  final levels = ValueNotifier<List<double>>(const []);
  final history = <String>[];
  final _alternatives = <String>[];
  MicState state = MicState.idle;
  bool get active => state != MicState.idle;
  String? problem;
  bool? arabic;
  bool sound = true;
  DateTime? startedAt;
  TextEditingValue _before = TextEditingValue.empty;
  Timer? _timeout, _restart, _silence;
  int _turn = 0;
  late List<String> _locales;
  int _localeIndex = 0;

  void _clearProblem() {
    if (problem == null) return;
    problem = null;
    notifyListeners();
  }

  void selectLanguage(bool useArabic) {
    if (active) return;
    arabic = useArabic;
    problem = null;
    notifyListeners();
  }

  void toggleSound() {
    sound = !sound;
    if (sound) cue('start');
    notifyListeners();
  }

  void cue(String name) {
    if (sound) unawaited(playCue(name));
  }

  void reset() {
    cancel();
    history.clear();
    input.clear();
    problem = null;
    notifyListeners();
  }

  void restore(String text) {
    if (active) return;
    if (input.text.trim().isNotEmpty && !history.contains(input.text)) {
      history.add(input.text);
    }
    _write(text);
    notifyListeners();
  }

  void _write(String text) {
    input.value = TextEditingValue(
        text: text, selection: TextSelection.collapsed(offset: text.length));
  }

  Future<void> start(bool useArabic) async {
    if (active) return;
    final turn = ++_turn;
    arabic = useArabic;
    _before = input.value;
    _alternatives.clear();
    _localeIndex = 0;
    problem = null;
    startedAt = null;
    levels.value = const [];
    state = MicState.starting;
    notifyListeners();
    voice.onError = (_) {
      if (turn == _turn) _finish('voice_access');
    };
    _timeout = Timer(const Duration(minutes: 2), stop);
    try {
      final ready = await voice.prepare();
      if (turn != _turn) return;
      if (!ready) {
        _finish('voice_access');
        return;
      }
      final available = await voice.locales();
      if (turn != _turn) return;
      _locales = speechLocales(useArabic, available);
      await _listen();
    } catch (_) {
      if (turn == _turn) _finish('voice_unavailable');
    }
  }

  // Each platform session rewrites its own hypothesis. Freeze its prefix so
  // a pause, a new session or a late callback cannot erase earlier phrases.
  Future<void> _listen() async {
    final turn = ++_turn;
    final prefix = input.text;
    var received = false;
    var finalized = false;
    var segment = '';
    // Android can finalize an intermediate phrase without ending the session.
    // The next callback can contain either the whole utterance or just its tail.
    voice.onSegment = () {
      if (turn == _turn) {
        segment = input.text.substring(prefix.trimRight().length).trim();
      }
    };
    _restart = null;
    voice.onListening = () {
      if (turn != _turn || state == MicState.stopping) return;
      if (startedAt == null) {
        startedAt = DateTime.now();
        cue('start');
      }
      state = MicState.listening;
      notifyListeners();
    };
    voice.onLevel = (value) {
      if (turn != _turn || state != MicState.listening || !value.isFinite) {
        return;
      }
      final history = levels.value;
      levels.value = [...history.skip(history.length >= 72 ? 1 : 0), value];
    };
    void complete() {
      if (turn != _turn) return;
      if (!conversation && state != MicState.stopping && received) {
        // Android ends a session on a short pause. Reopen once per productive
        // turn, with a quiet timeout instead of an endless empty retry loop.
        _silence?.cancel();
        _silence = Timer(const Duration(seconds: 8), stop);
        _resume();
      } else if (conversation && received && !finalized) {
        _finish('voice_incomplete');
      } else {
        _finish(input.text == _before.text ? 'voice_empty' : null);
      }
    }

    voice.onDone = complete;
    // Some engines deliver the corrected final transcript immediately but
    // delay the done event. Only shorten the wait after an explicit stop.
    voice.onFinal = () {
      if (turn != _turn || !received) return;
      finalized = true;
      if (conversation && state == MicState.stopping) {
        _timeout?.cancel();
        _timeout = Timer(const Duration(milliseconds: 280), complete);
      }
    };
    voice.onError = (code) {
      if (turn != _turn) return;
      switch (code) {
        case 'error_no_match':
        case 'error_speech_timeout':
        case 'no-speech':
          if (conversation && received) {
            _finish('voice_incomplete');
          } else {
            complete();
          }
        case 'error_language_not_supported':
        case 'error_language_unavailable':
        case 'error_language_not_available':
        case 'language-not-supported':
          if (!received &&
              state != MicState.stopping &&
              _localeIndex + 1 < _locales.length) {
            _localeIndex++;
            _resume();
          } else {
            _finish('voice_language_error');
          }
        case 'error_permission':
        case 'error_not_allowed':
        case 'not-allowed':
        case 'error_insufficient_permissions':
          _finish('voice_permission');
        default:
          _finish('voice_unavailable');
      }
    };
    try {
      await voice.listen(_locales[_localeIndex], (words) {
        if (turn != _turn || words.trim().isEmpty) return;
        _silence?.cancel();
        received = true;
        // Every update needs its own final result. A corrected phrase can
        // arrive after an earlier final result on some platforms.
        finalized = false;
        final next = words.trim();
        final cumulative = next == segment || next.startsWith('$segment ');
        final text = [prefix.trimRight(), if (!cumulative) segment, next]
            .where((s) => s.isNotEmpty)
            .join(' ');
        // A final correction can occasionally omit a whole clause. Make the
        // previous longer reading recoverable without duplicating it inline.
        if (input.text.length > text.length &&
            !_alternatives.contains(input.text)) {
          _alternatives.add(input.text);
        }
        _write(text);
        // Some web engines stay open across sentence boundaries. A quiet
        // interval after a partial result ends only a hands-free turn.
        if (conversation && state == MicState.listening) {
          // Give the recognizer a little longer when speech is still loud.
          // Bound the extension so background noise cannot keep a turn open.
          _silence = Timer(const Duration(milliseconds: 1700), () {
            if (turn != _turn) return;
            final levelsNow = levels.value;
            if (levelsNow.isNotEmpty && levelsNow.last > .45) {
              _silence = Timer(const Duration(milliseconds: 900), stop);
            } else {
              stop();
            }
          });
        }
      });
    } catch (_) {
      if (turn == _turn) _finish('voice_unavailable');
    }
  }

  void _resume() {
    ++_turn;
    _restart = Timer(const Duration(milliseconds: 240), _listen);
  }

  Future<void> stop() async {
    if (!active || state == MicState.stopping) return;
    if (_restart != null || state == MicState.starting) {
      cancel();
      return;
    }
    final turn = _turn;
    state = MicState.stopping;
    notifyListeners();
    _silence?.cancel();
    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: 3), cancel);
    try {
      await voice.stop();
    } catch (_) {
      if (turn == _turn) cancel();
    }
  }

  void _finish(String? error, {bool discard = false}) {
    ++_turn;
    _clearTimers();
    voice.detach();
    holdHint.value = null;
    if (discard) {
      input.value = _before;
    } else if (input.text != _before.text) {
      history.addAll({..._alternatives, input.text});
    }
    _alternatives.clear();
    state = MicState.idle;
    problem = error;
    if (startedAt != null) cue(discard ? 'discard' : 'stop');
    notifyListeners();
  }

  void _clearTimers() {
    _restart?.cancel();
    _restart = null;
    _silence?.cancel();
    _timeout?.cancel();
  }

  void discard() => cancel(discard: true);

  void cancel({bool discard = false}) {
    if (!active) return;
    unawaited(voice.cancel().catchError((Object _) {}));
    final interrupted = conversation && !discard && input.text.isNotEmpty;
    _finish(interrupted ? 'voice_incomplete' : null, discard: discard);
  }

  @override
  void dispose() {
    ++_turn;
    _clearTimers();
    if (active) unawaited(voice.cancel().catchError((Object _) {}));
    voice.detach();
    levels.dispose();
    holdHint.dispose();
    input.removeListener(_clearProblem);
    super.dispose();
  }
}
