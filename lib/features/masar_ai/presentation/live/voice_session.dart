import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/cloud_chat.dart';
import '../chat_controller.dart';
import '../dictation.dart';
import 'speech_output.dart';

enum VoicePhase { connecting, listening, thinking, speaking, paused }

/// A voice conversation shares the existing chat, but never the typed draft.
/// Only a completed recognition turn may trigger a network request.
class VoiceSession extends ChangeNotifier {
  VoiceSession({
    required this.chat, required VoiceInput voice, required this.arabic,
    required this.speaker,
  }) : mic = (Dictation(TextEditingController(),voice,conversation:true)..sound=false) {
    mic.addListener(_recognitionChanged);
  }

  final ChatController chat;
  final Dictation mic;
  final SpeechOutput speaker;
  final bool arabic;
  VoicePhase phase=VoicePhase.paused;
  String caption='';
  String? problem;
  bool audioUnavailable=false;
  int _generation=0;
  bool _closed=false;
  bool _waitingForMic=false;
  Timer? _nextTurn;

  bool _current(int id)=>!_closed && _generation==id;

  void _set(VoicePhase value){
    phase=value;
    notifyListeners();
  }

  Future<void> begin() async {
    if(_closed || chat.busy) return;
    final greeting = chat.turns.isEmpty
      ? (arabic ? 'مرحبًا، ماذا تريد أن ترسل؟' : 'Hi, what are you sending?')
      : (arabic ? 'تفضّل، أنا أستمع.' : 'Go ahead, I’m listening.');
    await _say(greeting,++_generation);
  }

  Future<void> _say(String text,int id) async {
    caption=text;
    _set(VoicePhase.speaking);
    if(!audioUnavailable){
      try {
        // Leave the original caption intact, but expand route symbols for speech.
        final spoken=text.replaceAll(RegExp('[→←]'),arabic?' إلى ':' to ')
            .replaceAll('·', ', ').replaceAll(RegExp(r'[*#`]'), '')
            .replaceAll(RegExp(r'\bOMR\b'),arabic?'ريال عماني':'Omani rials');
        final ok=await speaker.speak(spoken,arabic:arabic)
            .timeout(const Duration(seconds:90));
        if(!_current(id)) return;
        audioUnavailable=!ok;
      } catch (_) {
        if(!_current(id)) return;
        audioUnavailable=true;
        await _silence();
      }
    }
    if(!_current(id)) return;
    if(audioUnavailable){
      _set(VoicePhase.paused);
      return;
    }
    // Avoid hearing the device's own last syllable as a new user turn.
    _nextTurn=Timer(const Duration(milliseconds:350),(){
      if(_current(id)) listen();
    });
  }

  Future<void> listen() async {
    if(_closed || chat.busy || mic.active) return;
    final id=++_generation;
    _nextTurn?.cancel();
    problem=null;
    caption='';
    _set(VoicePhase.connecting);
    await _silence();
    if(!_current(id)) return;
    mic.input.clear();
    _waitingForMic=true;
    await mic.start(arabic);
  }

  void _recognitionChanged(){
    if(!_waitingForMic || _closed) return;
    if(mic.active){
      if(mic.state==MicState.listening && phase!=VoicePhase.listening){
        _set(VoicePhase.listening);
      }
      return;
    }
    _waitingForMic=false;
    final words=mic.input.text.trim();
    caption=words;
    problem=mic.problem;
    if(words.isEmpty) problem??='voice_empty';
    if(words.length>CloudChat.maxInput) problem='voice_limit';
    if(problem!=null){
      _set(VoicePhase.paused);
      return;
    }
    unawaited(_send(words,++_generation));
  }

  Future<void> _send(String words,int id) async {
    _set(VoicePhase.thinking);
    await chat.send(words,arabic:arabic);
    if(!_current(id)) return;
    if(chat.problem!=null || chat.turns.isEmpty){
      problem='ai_${chat.problem?.name ?? 'offline'}';
      _set(VoicePhase.paused);
      return;
    }
    await _say(chat.turns.last.answer,id);
  }

  void finishTurn(){
    if(phase==VoicePhase.listening && mic.input.text.trim().isNotEmpty){
      unawaited(mic.stop());
    }
  }

  Future<void> _silence() async {
    try {
      await speaker.stop().timeout(const Duration(seconds:2));
    } catch (_) {
      // A missing TTS service should not block the text transcript.
    }
  }

  void pause(){
    if(_closed) return;
    ++_generation;
    _nextTurn?.cancel();
    _waitingForMic=false;
    if(mic.active){
      caption=mic.input.text;
      mic.cancel();
    }
    unawaited(_silence());
    _set(VoicePhase.paused);
  }

  void end(){
    if(_closed) return;
    _closed=true;
    _nextTurn?.cancel();
    mic.removeListener(_recognitionChanged);
    mic.cancel();
    unawaited(_silence());
  }

  @override
  void dispose(){
    end();
    mic.dispose();
    mic.input.dispose();
    super.dispose();
  }
}
