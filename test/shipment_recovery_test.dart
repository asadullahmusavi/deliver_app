import 'dart:async';

import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/features/account/data/account_repository.dart';
import 'package:delivery_portal/features/account/presentation/inbox_controller.dart';
import 'package:delivery_portal/features/account/presentation/inbox_screen.dart';
import 'package:delivery_portal/features/shipments/data/shipments_api.dart';
import 'package:delivery_portal/features/shipments/data/shipments_repository_impl.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_controller.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  final readReceipt = Completer<void>();
  final cancelReceipt = Completer<void>();
  Completer<void>? pendingList;
  bool cancelled = false;
  int lists = 0, cancels = 0, tracks = 0;

  Map<String, dynamic> get shipment => {
        'tracking_number': 'OM123',
        'status_key': cancelled ? 'cancelled' : 'created',
        'can_cancel': !cancelled,
        'history': <dynamic>[],
      };

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    switch (path) {
      case '/me':
        return {'name': 'Salim', 'cod_enabled': false};
      case '/rewards':
        return {
          'points': 10,
          'free_shipments': 0,
          'points_per_shipment': 10,
          'free_shipment_threshold': 100,
          'referral_bonus': 20,
        };
      case '/booking-requests':
        return {
          'has_more': false,
          'items': [
            {
              'batch_id': '88888888-4444-4444-8888-aaaaaaaaaaaa',
              'total_omr': '2.500',
              'date': '2026-12-26',
              'status': 'approved',
              'payment_status': 'pending',
              'tracking_numbers': ['OM123'],
            }
          ],
        };
      case '/shipments':
        lists++;
        final snapshot = shipment;
        final gate = pendingList;
        pendingList = null;
        if (gate != null) await gate.future;
        return {
          'shipments': [snapshot]
        };
      case '/shipments/track':
        tracks++;
        expect(queryParameters?['tracking_number'], 'OM123');
        return {'shipment': shipment};
    }
    throw StateError(path);
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    switch (path) {
      case '/notifications/12/read':
        await readReceipt.future;
        return {'read_at': '2026-12-24T08:22:00Z'};
      case '/shipments/OM123/cancel':
        cancels++;
        await cancelReceipt.future;
        cancelled = true;
        throw TimeoutException('Server committed but reply was lost');
    }
    throw StateError(path);
  }
}

void main() {
  testWidgets('Missing statistics are distinct from confirmed zeroes',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final api = _Api();
    final response = api.pendingList = Completer<void>();
    final repository = ShipmentsRepositoryImpl(ShipmentsApi(api));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ShipmentsScreen(
                repository: repository, loc: loc, onNew: () {}))));
    expect(find.text('—'), findsNWidgets(4));
    response.completeError(const FormatException('Offline'));
    await tester.pumpAndSettle();
    expect(find.text('—'), findsNWidgets(4));
    final retry = find.text(loc.tr('retry'));
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text('—'), findsNothing);
    expect(find.text('0'), findsNWidgets(2));
    expect(api.lists, 2);
  });

  testWidgets(
      'Late cancellation reconciles after leaving both details and booking history',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final api = _Api();
    final repository = ShipmentsRepositoryImpl(ShipmentsApi(api));
    await tester.pumpWidget(LiveScope(
        client: api,
        child: MaterialApp(
            home: Scaffold(
                body: ShipmentsScreen(
                    repository: repository, loc: loc, onNew: () {})))));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text(loc.tr('booking_history')));
    await tap(find.text('OM123'));
    await tap(find.text(loc.tr('cancel_shipment')));
    await tester
        .tap(find.widgetWithText(FilledButton, loc.tr('cancel_shipment')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(api.cancels, 1);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(api.lists, 2);
    api.cancelReceipt.complete();
    await tester.pumpAndSettle();
    expect(api.lists, 3);
    expect(api.cancels, 1);
    expect(find.text(loc.tr('cancelled')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Tracking bypasses a stalled read and closing a cancelling sheet still updates history',
      (tester) async {
    tester.view.physicalSize = const Size(390, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final api = _Api();
    final repository = ShipmentsRepositoryImpl(ShipmentsApi(api));
    final list = ShipmentsController(repository);
    addTearDown(list.dispose);
    await list.loadShipments();
    expect(list.data!.single.statusKey, 'created');
    final inbox = InboxController(AccountRepository(api))
      ..data = [
        const ShipmentAlert(
            id: 12,
            title: 'Ready',
            body: 'Parcel ready',
            tracking: 'OM123',
            created: null,
            read: false),
      ];
    addTearDown(inbox.dispose);
    await tester.pumpWidget(LiveScope(
        client: api,
        child: MaterialApp(
            home: InboxScreen(inbox: inbox, shipments: repository, loc: loc))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ready'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ShipmentDetailSheet), findsOneWidget);
    expect(api.tracks, 1);
    api.readReceipt.completeError(const FormatException('Offline'));
    await tester.pumpAndSettle();
    expect(inbox.unread, 1);
    await tester.tap(find.text(loc.tr('cancel_shipment')));
    await tester.pumpAndSettle();
    await tester
        .tap(find.widgetWithText(FilledButton, loc.tr('cancel_shipment')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(api.cancels, 1);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(ShipmentDetailSheet), findsNothing);
    expect(find.text(loc.tr('inbox_read_failed')), findsOneWidget);
    final stale = api.pendingList = Completer<void>();
    final loading = list.loadShipments();
    api.cancelReceipt.complete();
    await tester.pump();
    stale.complete();
    await loading;
    expect(api.lists, 3);
    expect(api.cancels, 1);
    expect(api.tracks, 1);
    expect(list.data!.single.statusKey, 'cancelled');
    expect(tester.takeException(), isNull);
  });
}
