import '../../../core/utils/load_state.dart';
import '../data/account_repository.dart';

/// The header badge and the inbox always reflect the same confirmed read state.
class InboxController extends LoadState<List<ShipmentAlert>> {
  InboxController(this.repository);
  final AccountRepository repository;
  final _opening = <int>{};
  bool marking(int id) => _opening.contains(id);
  bool _closed = false;

  int get unread => data?.where((item) => !item.read).length ?? 0;

  int _revision = 0;
  bool _polling = false;

  // Keep the badge and scroll position intact while checking foreground updates.
  Future<void> poll() async {
    if (_polling || _closed || busy || _opening.isNotEmpty) return;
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
    if (_opening.isEmpty) await run(repository.notifications);
  }

  Future<void> markRead(ShipmentAlert item) async {
    if (item.read || busy || _closed || !_opening.add(item.id)) return;
    _revision++;
    notifyListeners();
    try {
      await repository.markRead(item.id);
      data =
          data?.map((row) => row.id == item.id ? row.asRead() : row).toList();
    } finally {
      _opening.remove(item.id);
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
