import '../../../core/utils/load_state.dart';
import '../data/account_repository.dart';

/// The header badge and the inbox always reflect the same confirmed read state.
class InboxController extends LoadState<List<ShipmentAlert>> {
  InboxController(this.repository);
  final AccountRepository repository;
  int? opening;
  bool _closed = false;

  int get unread => data?.where((item) => !item.read).length ?? 0;

  int _revision = 0;
  bool _polling = false;

  // Keep the badge and scroll position intact while checking foreground updates.
  Future<void> poll() async {
    if (_polling || _closed || busy || opening != null) return;
    _polling = true;
    final revision = _revision;
    try {
      final latest = await repository.notifications();
      if (!_closed && revision == _revision) {
        data = latest;
        failed = false;
        notifyListeners();
      }
    } on Exception {
      // A transient background failure leaves the last successful snapshot visible.
    } finally {
      _polling = false;
    }
  }

  Future<void> refresh() async {
    _revision++;
    if (opening == null) await run(repository.notifications);
  }

  Future<void> markRead(ShipmentAlert item) async {
    if (item.read || busy || opening != null || _closed) return;
    _revision++;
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
