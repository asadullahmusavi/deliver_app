import 'package:flutter/foundation.dart';
import '../data/branches_repository_impl.dart';

class BranchesController extends ChangeNotifier {
  BranchesController(this._repository);

  final BranchesRepositoryImpl _repository;

  bool isLoading = false;
  String query = '';
  List<String> branches = const <String>[];

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    try {
      branches = await _repository.fetchBranches();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }
}