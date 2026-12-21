import 'package:delivery_portal/app/app.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/response_list.dart';
import 'package:delivery_portal/core/utils/load_state.dart';
import 'package:delivery_portal/features/new_shipment/domain/carrier_quote.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/domain/shipment_entity.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements ShipmentsRepository {
  @override
  Future<List<ShipmentEntity>> fetchShipments() async => [];

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    if (trackingNumber == 'bad') throw const FormatException();
    return ShipmentDto.fromJson({'tracking_number': trackingNumber});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Disposed requests finish without notifying dead screens', () async {
    final state = LoadState<int>();
    final request = state.run(() async => 42);
    state.dispose();
    await request;
    expect(state.busy, isFalse);
  });

  test('Failed tracking clears the previous result', () async {
    final controller = ShipmentsController(_Repository());
    addTearDown(controller.dispose);
    await controller.track('  ok ');
    expect(controller.tracking.data?.trackingNumber, 'ok');
    await controller.track('bad');
    expect(controller.tracking.data, isNull);
    expect(controller.tracking.failed, isTrue);
    expect(controller.tracking.busy, isFalse);
  });

  test('Terminal statuses, numeric payment flags and step fallback', () {
    final item = ShipmentDto.fromJson({'paid_by_sender': 1, 'status': 'Delivered'});
    expect(item.paidBySender, isTrue);
    expect(item.stepIndex, 4);
    expect(item.isInProgress, isFalse);
    expect(ShipmentDto.fromJson({'status': 'cancelled'}).isInProgress, isFalse);
  });

  test('Nested empty lists stay empty and malformed lists fail', () {
    expect(responseList({'data': {'items': []}}, 'shipments'), isEmpty);
    expect(() => responseList({'error': 'offline'}, 'shipments'), throwsException);
  });

  test('Time sorting uses numeric hours and invalid quotes are rejected', () {
    final quotes = [
      const CarrierQuote('A', 2, 24),
      const CarrierQuote('B', 3, 8),
    ]..sort(CarrierQuote.byTime);
    expect(quotes.first.carrier, 'B');
    expect(() => CarrierQuote.fromJson({'carrier': 'A'}), throwsFormatException);
  });

  testWidgets('English and Arabic assets resolve named placeholders', (tester) async {
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('en')));
    expect(loc.tr('branches_matching', params: const {'companies': '2', 'branches': '5'}),
        '2 companies · 5 branches matching');
    await tester.runAsync(() => loc.load(const Locale('ar')));
    expect(loc.tr('sub_brand'), 'مسار');
    expect(loc.textDirection, TextDirection.rtl);
  });

  testWidgets('Demo tracking shows real detail fields on a compact screen', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(DeliveryPortalApp(localeController: loc));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'msr26124710');
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.text('Tariq Al Hinai'), findsOneWidget);
    expect(find.text('2.250 OMR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
