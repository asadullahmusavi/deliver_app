import 'package:flutter/foundation.dart';
import '../data/ai_composer_repository.dart';

class MasarAiController extends ChangeNotifier {
  MasarAiController(this._repository);

  final AiComposerRepository _repository;

  bool isLoading = false;
  List<String> drafts = const <String>[];

  Future<void> generateDrafts(String prompt) async {
    isLoading = true;
    notifyListeners();
    try {
      drafts = await _repository.composeOrders(prompt);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}