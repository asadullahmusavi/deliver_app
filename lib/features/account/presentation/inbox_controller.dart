import '../../../core/utils/load_state.dart';
import '../data/account_repository.dart';

/// The header badge and the inbox always reflect the same confirmed read state.
class InboxController extends LoadState<List<ShipmentAlert>> {
  InboxController(this.repository);
  final AccountRepository repository;
  int? opening;
  bool _closed = false;

  int get unread => data?.where((item) => !item.read).length ?? 0;

  Future<void> refresh() async {
    if (opening == null) await run(repository.notifications);
  }

  Future<void> markRead(ShipmentAlert item) async {
    if (item.read || busy || opening != null || _closed) return;
    opening = item.id;
    notifyListeners();
    try {
      await repository.markRead(item.id);
      data =
          data?.map((row) => row.id == item.id ? row.asRead() : row).toList();
    } finally {
      opening = null;
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
