import 'package:flutter/foundation.dart';

import '../data/cloud_chat.dart';

class ChatController extends ChangeNotifier {
  ChatController(this._api);
  final ChatApi _api;
  final List<ChatTurn> _turns = [];
  List<ChatTurn> get turns => List.unmodifiable(_turns);
  String? pending;
  bool _pendingArabic = false;
  bool _pendingVoice = false;
  ChatProblem? problem;
  bool _disposed = false;
  bool get configured => _api.configured;
  bool get busy => pending != null && problem == null;

  Future<void> send(String text,
      {required bool arabic, bool voice = false}) async {
    final prompt = text.trim();
    if (busy || prompt.isEmpty || _disposed) return;
    problem = null;
    pending = prompt;
    _pendingArabic = arabic;
    _pendingVoice = voice;
    notifyListeners();
    try {
      final answer =
          await _api.reply(prompt, _turns, arabic: arabic, voice: voice);
      if (_disposed) return;
      _turns.add(ChatTurn(prompt, answer));
      if (_turns.length > 20) _turns.removeAt(0);
      pending = null;
    } on ChatProblem catch (e) {
      problem = e;
    } on Exception {
      problem = ChatProblem.offline;
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> retry() async {
    final prompt = pending;
    if (prompt != null && problem != null) {
      await send(prompt, arabic: _pendingArabic, voice: _pendingVoice);
    }
  }

  void discardFailedVoiceTurn(String text) {
    if (_disposed || !_pendingVoice || problem == null || pending != text) {
      return;
    }
    pending = null;
    problem = null;
    notifyListeners();
  }

  void clear() {
    if (busy) return;
    _turns.clear();
    pending = null;
    problem = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _api.close();
    super.dispose();
  }
}
