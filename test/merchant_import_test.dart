import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_access.dart';
import 'package:delivery_portal/features/masar_ai/data/ai_composer_repository.dart';
import 'package:delivery_portal/features/masar_ai/data/portal_chat.dart';
import 'package:delivery_portal/features/masar_ai/presentation/masar_ai_screen.dart';
import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/data/merchant_rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _Client extends Fake implements ApiClient {
  int calls = 0;
  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    calls++;
    expect(path, '/shipments/quotes');
    final query = data as Map<String, dynamic>;
    expect(query.keys,
        unorderedEquals(['from', 'to', 'orders', 'sort', 'branch_pickup']));
    return {
      'quotes': [
        for (final (service, id, cod) in [
          ('standard', 2, false),
          ('standard', 3, true),
          ('vip', 4, true)
        ])
          {
            'carrier': 'Service $id',
            'price_omr': '$id.500',
            'pickup_fee_omr': '0.500',
            'service': service,
            'carrier_id': id,
            'eta_hours': 24,
            'cod_enabled': cod
          },
      ]
    };
  }
}

void main() {
  test('200 addresses use one flat-rate query with no recipient details',
      () async {
    final api = _Client();
    final rates = MerchantRates(api, const LatLng(23.55, 58.41));
    BulkOrder row(String address, {String? cod, int? carrier}) => BulkOrder(
        row: 2,
        name: 'Customer',
        phone: '+96891234567',
        address: address,
        contents: 'Books',
        service: 'standard',
        codAmount: cod,
        carrierId: carrier);
    final home = row('Seeb, Street 3');
    final point = importPoint(home)!;
    expect(importPoint(row('Seeb, Muscat')), isNull);
    expect(importPoint(row('House 22')), isNull);
    for (var i = 0; i < 200; i++) {
      expect((await rates.select(home, point))?.carrierId, 2);
    }
    expect(
        (await rates.select(row('Seeb', cod: '1.000'), point))?.carrierId, 3);
    expect(await rates.select(row('Seeb', cod: '1.000', carrier: 2), point),
        isNull);
    expect((await rates.select(home, point, preferVip: true))?.carrierId, 4);
    expect(api.calls, 1);
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
        'Small phone opens Excel and PDF choices from Masar AI without sending chat ($language)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(language)));
      final client = _Client();
      await tester.pumpWidget(MaterialApp(
          builder: (_, child) => LiveScope(
              client: client,
              child: MerchantScope(
                  access: MerchantAccess.approved,
                  refresh: () {},
                  submitted: (_) {},
                  child: Directionality(
                      textDirection: loc.textDirection, child: child!))),
          home: Scaffold(
              body: MasarAiScreen(
                  repository: AiComposerRepository(client),
                  createChat: () => PortalChat(client),
                  loc: loc))));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.attach_file_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.attach_file_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.download_outlined), findsNothing);
      expect(find.byIcon(Icons.table_chart_outlined), findsOneWidget);
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
      expect(client.calls, 0);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
