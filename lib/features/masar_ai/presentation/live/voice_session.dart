import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/cloud_chat.dart';
import '../chat_controller.dart';
import '../dictation.dart';
import 'speech_output.dart';

/// Short utterances keep spoken captions in view and avoid browser speech
/// engines stalling halfway through a long draft. Leave numbers intact.
Iterable<String> speechPhrases(String text) sync* {
  const limit = 150;
  var rest = text.trim();
  while (rest.length > limit) {
    final pause = rest.lastIndexOf(RegExp(r'[.!?؟،,]\s|\n'), limit - 1);
    final space = rest.lastIndexOf(' ', limit);
    final split = pause >= 45 ? pause + 1 : space;
    if (split <= 0) break;
    yield rest.substring(0, split).trimRight();
    rest = rest.substring(split).trimLeft();
  }
  if (rest.isNotEmpty) yield rest;
}

enum VoicePhase { connecting, listening, finishing, thinking, speaking, paused }

/// A voice conversation shares the existing chat, but never the typed draft.
/// Only a completed recognition turn may trigger a network request.
class VoiceSession extends ChangeNotifier {
  VoiceSession({
    required this.chat,
    required VoiceInput voice,
    required this.arabic,
    required this.speaker,
  }) : mic = (Dictation(TextEditingController(), voice, conversation: true)
          ..sound = false) {
    mic.addListener(_recognitionChanged);
  }

  final ChatController chat;
  final Dictation mic;
  final SpeechOutput speaker;
  bool arabic;
  bool reviewFirst = false;
  String draft = '';
  String lastReply = '';

  VoicePhase phase = VoicePhase.paused;
  String caption = '';
  String? problem;
  bool audioUnavailable = false;
  int _generation = 0;
  bool _closed = false;
  bool _waitingForMic = false;
  Timer? _nextTurn;

  void clearDraft() {
    if (phase != VoicePhase.paused || chat.busy) return;
    chat.discardFailedVoiceTurn(draft);
    draft = '';
    caption = '';
    problem = null;
    notifyListeners();
  }

  void toggleReview() {
    reviewFirst = !reviewFirst;
    notifyListeners();
  }

  void changeLanguage() {
    if (_closed || chat.busy) return;
    pause();
    arabic = !arabic;
    audioUnavailable = false;
    problem = null;
    caption = draft;
    lastReply = '';
    notifyListeners();
  }

  Future<void> replay() async {
    if (_closed || chat.busy || lastReply.isEmpty) return;
    pause();
    final id = ++_generation;
    await _silence();
    if (!_current(id)) return;
    audioUnavailable = false;
    problem = null;
    await _say(lastReply, id, resume: false);
  }

  Future<void> submit(String text) async {
    final words = text.trim();
    if (_closed ||
        chat.busy ||
        mic.active ||
        phase == VoicePhase.speaking ||
        words.isEmpty ||
        words.length > CloudChat.maxInput) {
      return;
    }
    _nextTurn?.cancel();
    if (mic.history.isEmpty || mic.history.last != words) {
      mic.history.add(words);
    }
    problem = null;
    caption = words;
    draft = '';
    // Match standalone commands only. A shipment containing these words
    // must still reach the assistant intact.
    final command = words
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064b-\u065f\u0640]'), '')
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll(RegExp(r'[.!?؟،,]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (const {
      'stop listening',
      'pause voice chat',
      'pause listening',
      'توقف عن الاستماع',
      'وقف الاستماع',
      'اوقف الاستماع'
    }.contains(command)) {
      caption = '';
      pause();
      return;
    }
    if (lastReply.isNotEmpty &&
        const {
          'repeat that',
          'say that again',
          'please repeat',
          'repeat please',
          'اعد الرد',
          'كرر الرد',
          'عيد الكلام',
          'عيد مرة ثانية',
          'كرر كلامك'
        }.contains(command)) {
      await replay();
      return;
    }
    await _send(words, ++_generation);
  }

  bool _current(int id) => !_closed && _generation == id;

  void _set(VoicePhase value) {
    phase = value;
    notifyListeners();
  }

  Future<void> begin() async {
    if (_closed || chat.busy) return;
    final greeting = chat.turns.isEmpty
        ? (arabic ? 'مرحبًا، ماذا تريد أن ترسل؟' : 'Hi, what are you sending?')
        : (arabic ? 'تفضّل، أنا أستمع.' : 'Go ahead, I’m listening.');
    await _say(greeting, ++_generation);
  }

  Future<void> _say(String text, int id, {bool resume = true}) async {
    lastReply = text;
    if (!audioUnavailable) {
      try {
        for (final phrase in speechPhrases(text)) {
          caption = phrase;
          _set(VoicePhase.speaking);
          // Expand symbols for playback without changing the transcript.
          final spoken = phrase
              .replaceAll(RegExp('[→←]'), arabic ? ' إلى ' : ' to ')
              .replaceAll('·', ', ')
              .replaceAll(RegExp(r'[*#`]'), '')
              .replaceAll(
                  RegExp(r'\bOMR\b'), arabic ? 'ريال عماني' : 'Omani rials');
          final ok = await speaker
              .speak(spoken, arabic: arabic)
              .timeout(const Duration(seconds: 40));
          if (!_current(id)) return;
          if (!ok) {
            audioUnavailable = true;
            break;
          }
        }
      } catch (_) {
        if (!_current(id)) return;
        audioUnavailable = true;
        await _silence();
      }
    }
    if (!_current(id)) return;
    if (audioUnavailable || !resume) {
      caption = draft.isEmpty ? text : draft;
      _set(VoicePhase.paused);
      return;
    }
    // Avoid hearing the device's own last syllable as a new user turn.
    _nextTurn = Timer(const Duration(milliseconds: 350), () {
      if (_current(id)) listen();
    });
  }

  Future<void> listen() async {
    if (_closed || chat.busy || mic.active) return;
    final id = ++_generation;
    _nextTurn?.cancel();
    problem = null;
    caption = '';
    _set(VoicePhase.connecting);
    await _silence();
    if (!_current(id)) return;
    mic.input.text = draft;
    draft = '';
    _waitingForMic = true;
    await mic.start(arabic);
  }

  void _recognitionChanged() {
    if (!_waitingForMic || _closed) return;
    if (mic.active) {
      if (mic.state == MicState.stopping) {
        caption = mic.input.text;
        _set(VoicePhase.finishing);
      } else if (mic.state == MicState.listening &&
          phase != VoicePhase.listening) {
        _set(VoicePhase.listening);
      }
      return;
    }
    _waitingForMic = false;
    final words = mic.input.text.trim();
    caption = words;
    problem = mic.problem;
    if (words.isEmpty) problem ??= 'voice_empty';
    if (words.length > CloudChat.maxInput) problem = 'voice_limit';
    if (problem != null || reviewFirst) {
      draft = words;
      _set(VoicePhase.paused);
      return;
    }
    unawaited(submit(words));
  }

  Future<void> _send(String words, int id) async {
    _set(VoicePhase.thinking);
    await chat.send(words, arabic: arabic, voice: true);
    if (!_current(id)) {
      // Pausing a pending reply must never restart playback or the mic.
      if (!_closed && phase == VoicePhase.paused) {
        if (chat.problem == null && chat.turns.isNotEmpty) {
          lastReply = caption = chat.turns.last.answer;
        } else {
          draft = words;
          problem = 'ai_${chat.problem?.name ?? 'offline'}';
        }
        notifyListeners();
      }
      return;
    }
    if (chat.problem != null || chat.turns.isEmpty) {
      draft = words;
      problem = 'ai_${chat.problem?.name ?? 'offline'}';
      _set(VoicePhase.paused);
      return;
    }
    await _say(chat.turns.last.answer, id);
  }

  void finishTurn() {
    if (phase == VoicePhase.listening && mic.input.text.trim().isNotEmpty) {
      unawaited(mic.stop());
    }
  }

  Future<void> _silence() async {
    try {
      await speaker.stop().timeout(const Duration(seconds: 2));
    } catch (_) {
      // A missing TTS service should not block the text transcript.
    }
  }

  void pause() {
    if (_closed) return;
    ++_generation;
    _nextTurn?.cancel();
    _waitingForMic = false;
    if (mic.active) {
      draft = mic.input.text.trim();
      caption = draft;
      mic.cancel();
    }
    unawaited(_silence());
    _set(VoicePhase.paused);
  }

  void end() {
    if (_closed) return;
    _closed = true;
    _nextTurn?.cancel();
    mic.removeListener(_recognitionChanged);
    mic.cancel();
    unawaited(_silence());
  }

  @override
  void dispose() {
    end();
    mic.dispose();
    mic.input.dispose();
    super.dispose();
  }
}
