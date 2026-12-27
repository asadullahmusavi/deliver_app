import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/account/data/account_repository.dart';
import 'package:delivery_portal/features/account/presentation/inbox_controller.dart';
import 'package:delivery_portal/features/shipments/data/shipments_api.dart';
import 'package:delivery_portal/features/shipments/data/shipments_repository_impl.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_controller.dart';
import 'package:delivery_portal/shell/floating_dock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  bool offline = false;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (offline) throw const FormatException();
    expect(queryParameters?['limit'], 40);
    final older = queryParameters?['before'] == 2;
    final newer = queryParameters?['after'] == 2;
    if (path == ApiEndpoints.shipments) {
      return {
        'shipments': [
          {'tracking_number': older ? 'A' : 'B', 'status_key': 'created'}
        ],
        if (!older) 'next_before': 2,
        'totals': {'sent': 2, 'in_progress': 2, 'delivered': 0},
      };
    }
    expect(path, ApiEndpoints.notifications);
    return {
      'items': [
        {
          'id': older ? 1 : newer ? 3 : 2,
          'title': 'Update', 'body': 'Status changed', 'read_at': null,
        }
      ],
      if (!older && !newer) 'next_before': 2,
      'unread': newer ? 3 : 2,
    };
  }
}

void main() {
  test('Pages and last successful totals survive an offline refresh', () async {
    final api = _Api();
    final repository = ShipmentsRepositoryImpl(ShipmentsApi(api));
    addTearDown(repository.dispose);
    final model = ShipmentsController(repository);
    addTearDown(model.dispose);
    await model.loadShipments();
    expect(model.hasMore, isTrue);
    expect(model.totals?['sent'], 2);
    await model.loadMore();
    final updated = model.lastUpdated;
    expect(model.hasMore, isFalse);
    api.offline = true;
    await model.loadShipments();
    expect(model.failed, isTrue);
    expect(model.data!.map((e) => e.trackingNumber), ['B', 'A']);
    expect(model.lastUpdated, updated);
    expect(model.totals?['sent'], 2);
  });

  test('Polling appends only new alerts and keeps the older cursor', () async {
    final model = InboxController(PagedAccountRepository(_Api()));
    addTearDown(model.dispose);
    await model.refresh();
    expect(model.unread, 2);
    await model.poll();
    expect(model.unread, 3);
    expect(model.hasMore, isTrue);
    await model.loadMore();
    expect(model.hasMore, isFalse);
    expect(model.data!.map((item) => item.id), [3, 2, 1]);
  });

  testWidgets('Navigation works on short windows with very large text',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 260);
    addTearDown(tester.view.reset);
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('ar')));
    var selected = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          bottomNavigationBar: MediaQuery(
              data: const MediaQueryData(
                  size: Size(320, 260), textScaler: TextScaler.linear(2)),
              child: FloatingDock(loc, 0, (i) => selected = i))),
    ));
    await tester.tap(find.byTooltip(loc.tr('nav_all_shipments')));
    expect(selected, 2);
    expect(tester.takeException(), isNull);
  });
}
