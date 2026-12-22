import 'package:flutter/foundation.dart';

import '../data/cloud_chat.dart';

class ChatController extends ChangeNotifier {
  ChatController(this._api);
  final CloudChat _api;
  final List<ChatTurn> _turns = [];
  List<ChatTurn> get turns => List.unmodifiable(_turns);
  String? pending;
  ChatProblem? problem;
  bool _disposed = false;
  bool get configured => _api.configured;
  bool get busy => pending != null && problem == null;

  Future<void> send(String text, {required bool arabic}) async {
    final prompt = text.trim();
    if (busy || prompt.isEmpty || _disposed) return;
    problem = null;
    pending = prompt;
    notifyListeners();
    try {
      final answer = await _api.reply(prompt, _turns, arabic: arabic);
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
