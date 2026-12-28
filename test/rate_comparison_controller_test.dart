import 'dart:async';

import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _Api extends Fake implements ApiClient {
  final requests = <Map<String, dynamic>>[];
  final replies = <Completer<Map<String, dynamic>>>[];

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) {
    expectSync(path, ApiEndpoints.quotes);
    requests.add(data! as Map<String, dynamic>);
    replies.add(Completer<Map<String, dynamic>>());
    return replies.last.future;
  }
}

NewShipmentController _rates(_Api api) => NewShipmentController(api,
    from: const LatLng(23.556, 58.405), to: const LatLng(23.613, 58.484));

Map<String, dynamic> _rate(String name, int price, int hours) =>
    {'carrier': name, 'price_omr': price, 'eta_hours': hours};

void main() {
  testWidgets('Rapid edits request only the last parcel count and branch',
      (tester) async {
    final api = _Api();
    final rates = _rates(api)..scheduleComparison();
    addTearDown(rates.dispose);
    await tester.pump(const Duration(milliseconds: 200));
    rates
      ..change(count: 3, pickup: 'Depot')
      ..scheduleComparison();
    await tester.pump(const Duration(milliseconds: 200));
    expect(rates.scheduled, isTrue);
    expect(api.requests, isEmpty);
    await tester.pump(const Duration(milliseconds: 60));
    expect(rates.scheduled, isFalse);
    expect(rates.busy, isTrue);
    expect(api.requests.single['orders'], 3);
    expect(api.requests.single['branch'], 'Depot');
    expect(api.requests.single['branch_pickup'], isTrue);
    api.replies.single.complete({'quotes': []});
    await tester.pump();
    expect(rates.busy, isFalse);
    expect(rates.data, isEmpty);
  });

  testWidgets('Manual review skips the delay and shares the active request',
      (tester) async {
    final api = _Api();
    final rates = _rates(api)..scheduleComparison();
    addTearDown(rates.dispose);
    final first = rates.compare();
    expect(rates.scheduled, isFalse);
    rates.sort(true);
    expect(rates.compare(), same(first));
    rates.scheduleComparison();
    api.replies.single.complete({
      'quotes': [
        _rate('Slow', 1, 12),
        _rate('Quick', 2, 2),
        _rate('B', 1, 4),
        _rate('A', 1, 4),
        _rate('Express', 3, 2),
      ]
    });
    await first;
    Iterable<String> names() => rates.data!.map((rate) => rate.carrier);
    expect(names(), ['Quick', 'Express', 'A', 'B', 'Slow']);
    rates.sort(false);
    expect(names(), ['A', 'B', 'Slow', 'Quick', 'Express']);
    await tester.pump(const Duration(seconds: 1));
    expect(api.requests, hasLength(1));
  });

  test('Old responses cannot reset loading or overwrite the latest rates',
      () async {
    final api = _Api();
    final rates = _rates(api);
    addTearDown(rates.dispose);
    final first = rates.compare();
    rates.change(count: 2, pickup: null);
    final second = rates.compare();
    rates.change(count: 2, pickup: 'Depot');
    final latest = rates.compare();
    api.replies[0].complete({
      'quotes': [_rate('Old', 1, 2)]
    });
    await first;
    expect(rates.busy, isTrue);
    expect(rates.data, isNull);
    api.replies[2].complete({
      'quotes': [_rate('Current', 2, 4)]
    });
    await latest;
    api.replies[1].completeError(StateError('Previous route closed'));
    await second;
    expect(rates.failed, isFalse);
    expect(rates.data!.single.carrier, 'Current');
    expect(rates.lastQuery!.quotes!.single['carrier'], 'Current');
    expect(rates.lastQuery!.request['branch'], 'Depot');
    rates.change(count: 2, pickup: null);
    expect(rates.data, isNull);
    expect(rates.lastQuery, isNull);
  });

  test('Invalid data allows a fresh comparison', () async {
    final api = _Api();
    final rates = _rates(api);
    addTearDown(rates.dispose);
    final first = rates.compare();
    api.replies.first.complete({
      'quotes': [null]
    });
    await first;
    expect(rates.failed, isTrue);
    expect(rates.busy, isFalse);
    final retry = rates.compare();
    expect(rates.failed, isFalse);
    expect(rates.lastQuery, isNull);
    api.replies.last.complete({'quotes': []});
    await retry;
    expect(rates.data, isEmpty);
    expect(rates.lastQuery!.quotes, isEmpty);
    expect(rates.lastQuery!.check, isNull);
  });

  testWidgets('Disposal cancels timers and ignores late results',
      (tester) async {
    final api = _Api();
    _rates(api)
      ..scheduleComparison()
      ..dispose();
    final rates = _rates(api);
    final request = rates.compare();
    rates.dispose();
    api.replies.single.complete({
      'quotes': [_rate('Late', 1, 2)]
    });
    await request;
    await tester.pump(const Duration(seconds: 1));
    expect(rates.data, isNull);
    expect(api.requests, hasLength(1));
  });
}
