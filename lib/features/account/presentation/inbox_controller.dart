import '../../../core/utils/load_state.dart';
import '../data/account_repository.dart';

/// The header badge and the inbox always reflect the same confirmed read state.
class InboxController extends LoadState<List<ShipmentAlert>> {
  InboxController(this.repository);
  final AccountRepository repository;
  final _opening = <int>{};
  bool marking(int id) => _opening.contains(id);
  bool _closed = false;

  int? _cursor;
  int? _total;
  bool get hasMore => _cursor != null;
  int get unread => _total ?? data?.where((item) => !item.read).length ?? 0;

  int _revision = 0;
  bool _polling = false;

  // Keep the badge and scroll position intact while checking foreground updates.
  Future<void> poll() async {
    if (_polling || _closed || busy || _opening.isNotEmpty) return;
    _polling = true;
    final revision = _revision;
    try {
      final current = data ?? const <ShipmentAlert>[];
      final repo = repository;
      if (repo is PagedAccountRepository) {
        final page = await repo.page(after: current.isEmpty ? null : current.first.id);
        if (_closed || revision != _revision) return;
        // A burst larger than one page needs a fresh continuation, otherwise
        // older visible entries would be separated from new ones by a gap.
        if (page.cursor != null || current.isEmpty || page.unread == null) {
          _cursor = page.cursor;
          data = page.items;
        } else {
          data = [...page.items, ...current];
        }
        _total = page.unread;
      } else {
        final latest = await repo.notifications();
        if (_closed || revision != _revision) return;
        data = latest;
      }
      if (!_closed) {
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
    if (_opening.isNotEmpty) return;
    final repo = repository;
    await run(() async {
      if (repo is! PagedAccountRepository) return repo.notifications();
      final page = await repo.page();
      _cursor = page.cursor;
      _total = page.unread;
      return page.items;
    }, keepData: true);
  }

  Future<void> loadMore() async {
    final repo = repository;
    final before = _cursor;
    if (repo is! PagedAccountRepository || before == null ||
        _opening.isNotEmpty || busy || _closed) {
      return;
    }
    _revision++;
    await run(() async {
      final page = await repo.page(before: before);
      _cursor = page.cursor;
      _total = page.unread;
      return [...?data, ...page.items];
    }, keepData: true);
  }

  Future<void> markRead(ShipmentAlert item) async {
    if (item.read || busy || _closed || !_opening.add(item.id)) return;
    _revision++;
    notifyListeners();
    try {
      await repository.markRead(item.id);
      if (_total != null && _total! > 0 &&
          (data?.any((row) => row.id == item.id && !row.read) ?? false)) {
        _total = _total! - 1;
      }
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
