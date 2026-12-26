import 'dart:async';

import 'package:delivery_portal/features/account/data/account_repository.dart';
import 'package:delivery_portal/features/account/presentation/inbox_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _Inbox extends Fake implements AccountRepository {
  final reply = Completer<List<ShipmentAlert>>();
  int calls = 0;

  @override
  Future<List<ShipmentAlert>> notifications() {
    calls++;
    return reply.future;
  }

  @override
  Future<void> markRead(int id) async {}
}

void main() {
  final alert = ShipmentAlert.fromJson({
    'id': 1,
    'tracking_number': 'T123',
    'title': 'Driver assigned',
    'title_key': 'assigned_to_driver',
    'body': 'T123',
    'read_at': null,
  });
  test('A late foreground poll cannot undo a confirmed read', () async {
    final repo = _Inbox();
    final inbox = InboxController(repo)..data = [alert];
    addTearDown(inbox.dispose);
    final request = inbox.poll();
    await inbox.poll();
    expect(repo.calls, 1);
    await inbox.markRead(alert);
    repo.reply.complete([alert]);
    await request;
    expect(inbox.unread, 0);
    expect(inbox.data!.single.titleKey, 'assigned_to_driver');
  });
  test('Unavailable network keeps existing notifications during polling',
      () async {
    final repo = _Inbox();
    final inbox = InboxController(repo)..data = [alert];
    addTearDown(inbox.dispose);
    final request = inbox.poll();
    repo.reply.completeError(const FormatException());
    await request;
    expect(inbox.unread, 1);
    expect(inbox.busy, isFalse);
  });
}
