import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/data/excel_review.dart';
import 'package:delivery_portal/features/new_shipment/data/import_companies.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/presentation/excel_import_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _Api extends Fake implements ApiClient {
  int loads = 0;
  bool retry = false;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    expect(path, ApiEndpoints.carriers);
    loads++;
    if (retry && loads == 1) throw const FormatException();
    return {
      'pickup_fee_baisa': 500,
      'points_per_shipment': 10,
      'carriers': [
        for (final (id, name) in [(1, 'Swift'), (2, 'Courier')])
          {
            'id': id,
            'name': name,
            'rates': [
              for (final (service, fee, branch) in [
                ('standard', 1000, null),
                ('vip', 2400, null),
                ('standard', 900, 8)
              ])
                {
                  'service': service,
                  'branch_id': branch,
                  'price_baisa': fee,
                  'eta_hours': 12,
                  'cod': id == 2 && branch == null
                },
            ],
          }
      ]
    };
  }
}

ExcelReview _sheet(int count, {bool ar = false}) {
  return ExcelReview(OrderSheet([
    const ExcelRow(1, {
      'A': 'Name',
      'B': 'Phone',
      'C': 'Address',
      'D': 'Contents',
      'E': 'Delivery company',
      'F': 'Pickup address',
      'G': 'Service',
    }),
    for (int n = 0; n < count; n++)
      ExcelRow(n + 2, {
        'A': 'Recipient $n',
        'B': '${91000000 + n}',
        'C': 'Sohar',
        'D': 'Book',
        if (n == 0) 'E': 'courier',
        'F': n.isEven ? 'Seeb' : 'Nizwa',
      })
  ], arabic: ar));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loc = {
    for (final ar in [false, true]) ar: AppLocaleController()
  };
  setUpAll(() async {
    for (final entry in loc.entries) {
      await entry.value.load(Locale(entry.key ? 'ar' : 'en'));
    }
  });
  tearDownAll(() {
    for (final l in loc.values) {
      l.dispose();
    }
  });
  test('exact name, ID, service, branch and COD eligibility for the file',
      () async {
    final api = _Api();
    final directory = await ImportCompanies.load(api);
    final review = _sheet(6);
    final rows = review.rows;
    expect(directory.match(rows.first)?.id, 2);
    rows.first.edit({'carrier_id': '1'});
    expect(directory.match(rows.first), isNull);
    rows[1].edit({'carrier_name': 'Partial'});
    rows[2].edit({'service': 'VIP'});
    rows[3].edit({'branch_id': '8'});
    rows[4].edit({'cod_omr': '10.000'});
    rows[5].edit({'carrier_id': '١'});
    expect(directory.match(rows[5])?.name, 'Swift');
    final options = directory.options(rows, bulk: true);
    expect(options.keys.where((r) => r.branch == 8).length, 2);
    for (final item in options.entries) {
      expect(item.value, isNot(contains(rows.first)));
      expect(item.value, isNot(contains(rows[1])));
      expect(item.value, isNot(contains(rows[5])));
      expect(item.value.contains(rows[2]), item.key.service == 'vip');
      expect(item.value.contains(rows[3]), item.key.branch == 8);
      expect(item.value.contains(rows[4]), item.key.cod);
    }
    final duplicate = ImportCompanies([...directory.rates, ...directory.rates]);
    expect(duplicate.match(rows[5]), isNull);
    expect(api.loads, 1);
  });

  test('pickup corrections stay with the source addresses', () {
    final review = _sheet(4);
    expect(review.multiplePickups, isTrue);
    expect(review.rows.map((r) => review.pickupFor(r)?.name),
        ['Seeb', 'Nizwa', 'Seeb', 'Nizwa']);
    const newPin = Place('Muscat', LatLng(23.59, 58.41));
    review.selectRowPickup(review.rows[1], newPin);
    expect(review.pickupFor(review.rows[3]), newPin);
    expect(review.pickupFor(review.rows[2])?.name, 'Seeb');
  });

  testWidgets(
      'file opens editable review, selects a service and validates COD before payment',
      (tester) async {
    tester.view.physicalSize = const Size(1840, 1120);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _Api();
    final review = _sheet(1);
    review.rows.first.edit({'carrier_name': '', 'phone': '+96891000000'});
    List<BulkOrder>? checkout;
    await tester.pumpWidget(MaterialApp(
        home: ExcelImportScreen(review,
            loc: loc[false]!,
            client: api,
            choosePlace: (_) {},
            replaceFile: () {},
            onContinue: () => checkout = review.orders())));
    await tester.pumpAndSettle();
    expect(find.text('Review order'), findsOneWidget);
    expect(find.text('Pickup from sender'), findsOneWidget);
    expect(find.text('Recipient 0'), findsOneWidget);
    expect(find.text('91000000'), findsOneWidget);
    expect(find.text('Book'), findsOneWidget);
    expect(find.text('Choose delivery company and service'), findsOneWidget);
    expect(find.text('Total'), findsNothing);
    await tester.enterText(
        find.byKey(const ValueKey('detail_recipient')), 'Salma');
    await tester.enterText(
        find.byKey(const ValueKey('checkout_recipient_phone')),
        '+968 9123 4567');
    await tester.enterText(
        find.byKey(const ValueKey('detail_contents')), 'Coffee');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose delivery company and service'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Courier').last);
    await tester.pumpAndSettle();
    expect(find.text('Courier · VIP'), findsOneWidget);
    expect(find.text('Split by company'), findsOneWidget);
    expect(find.text('2.900 OMR'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('import-cod-2')));
    await tester.pumpAndSettle();
    expect(find.text('Continue to payment'), findsNothing);
    await tester.enterText(
        find.byKey(const ValueKey('import-amount-2')), '13.750');
    await tester.pumpAndSettle();
    expect(checkout, isNull);
    expect(find.text('2.900 OMR'), findsOneWidget);
    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();
    expect(checkout!.single.name, 'Salma');
    expect(checkout!.single.phone, '+96891234567');
    expect(checkout!.single.contents, 'Coffee');
    expect(checkout!.single.carrierId, 2);
    expect(checkout!.single.service, 'vip');
    expect(checkout!.single.codAmount, '13.750');
  });

  for (final ar in [false, true]) {
    testWidgets(
        'apply to 104 blanks, preserve supplied company and edit one row, ar=$ar',
        (tester) async {
      tester.view.physicalSize = const Size(350, 790);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = _Api()..retry = true;
      final review = _sheet(105, ar: ar);
      List<BulkOrder>? checkout;
      await tester.pumpWidget(MaterialApp(
          home: Directionality(
              textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
              child: ExcelImportScreen(review,
                  loc: loc[review.sheet.arabic]!,
                  client: api,
                  choosePlace: (_) {},
                  replaceFile: () {},
                  onContinue: () => checkout = review.orders()))));
      await tester.pumpAndSettle();
      await tester.tap(
          find.text(ar ? 'تحميل شركات التوصيل' : 'Load delivery companies'));
      await tester.pumpAndSettle();
      expect(api.loads, 2);
      expect(checkout, isNull);
      final choose = ar ? 'اختر شركة التوصيل' : 'Choose delivery company';
      await tester.tap(find.widgetWithText(FilledButton, choose));
      await tester.pumpAndSettle();
      expect(
          find.textContaining(ar ? 'تطبيق على 104 طلب' : 'Apply to 104 orders'),
          findsWidgets);
      await tester.tap(find.text('Swift').first);
      await tester.pumpAndSettle();
      expect(checkout, isNull);
      expect(review.rows[0]['carrier_name'], 'courier');
      expect(review.rows.last['carrier_id'], '1');
      final search = find.byType(TextField).first;
      await tester.enterText(search, 'Recipient 104');
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const ValueKey('detail_recipient-104')), 'Aisha');
      await tester.pumpAndSettle();
      expect(find.text('Aisha'), findsOneWidget);
      await tester.enterText(search, 'Recipient 0');
      await tester.pumpAndSettle();
      expect(find.text('Aisha'), findsNothing);
      final service = find.byKey(const ValueKey('import-service-2'));
      await tester.ensureVisible(service);
      await tester.pumpAndSettle();
      await tester.tap(service);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Courier').last);
      await tester.pumpAndSettle();
      await tester
          .tap(find.text(ar ? 'المتابعة للدفع' : 'Continue to payment'));
      await tester.pumpAndSettle();
      expect(checkout, hasLength(105));
      expect(checkout!.first.carrierId, 2);
      expect(checkout!.first.service, 'vip');
      expect(checkout!.last.name, 'Aisha');
      expect(checkout!.last.carrierId, 1);
      expect(checkout!.last.service, 'standard');
      expect(api.loads, 2);
    });
  }

  test('missing pickup and contact must not copy another order', () {
    final review = ExcelReview(OrderSheet(const [
      ExcelRow(
          1, {'A': 'From', 'B': 'To', 'C': 'From Phone', 'D': 'From name'}),
      ExcelRow(
          2, {'A': 'Sohar', 'B': 'Salalah', 'C': '91234567', 'D': 'Mariam'}),
      ExcelRow(3, {'B': 'Nizwa'}),
    ]));
    expect(review.pickupFor(review.rows.first)?.name, 'Sohar');
    expect(review.pickupFor(review.rows.last), isNull);
    expect(review.contactPhone, isEmpty);
    expect(review.common('pickup_name'), isEmpty);
    review.selectRowPickup(
        review.rows.last, const Place('Seeb', LatLng(23.6, 58.2)));
    expect(review.pickupFor(review.rows.first)?.name, 'Sohar');
    expect(review.pickupFor(review.rows.last)?.name, 'Seeb');
  });

  test('only one real carrier can match before filtering services', () {
    const standard =
        ImportRate(1, 'Msh-waar', 'standard', null, true, 2000, 24);
    const vip = ImportRate(2, 'Msh waar', 'vip', null, true, 3000, 12);
    final row = _sheet(1).rows.single;
    row.edit({'carrier_name': 'mshwaar'});
    expect(ImportCompanies([standard]).match(row), standard);
    expect(ImportCompanies([standard, vip]).match(row), isNull);
    row.edit({'carrier_name': 'Msh-waar'});
    expect(ImportCompanies([standard, vip]).match(row), standard);
    row.edit({'carrier_name': 'Msh'});
    expect(ImportCompanies([standard]).match(row), isNull);
    expect(ImportCompanies.unassigned(row), isFalse);
  });

  test('a printed short name resolves only against a unique directory entry',
      () {
    const rate =
        ImportRate(1, 'Dalli Delivery LLC', 'standard', null, false, 2000, 24);
    const arabic =
        ImportRate(2, 'شركة مشوار للتوصيل', 'standard', null, false, 2000, 24);
    final row = _sheet(1).rows.single;
    final available = ImportCompanies([rate, arabic]);
    row.edit({'carrier_name': 'dalli'});
    expect(available.match(row), rate);
    expect(
        ImportCompanies([rate], names: {1: rate.name, 7: 'Dalli Logistics'})
            .match(row),
        isNull);
    row.edit({'carrier_name': 'Dalli Express'});
    expect(available.match(row), isNull);
    row.edit({'carrier_name': 'مشوار'});
    expect(available.match(row), arabic);
    row.edit({'carrier_id': '1'});
    expect(available.match(row), isNull);
    row.edit({'carrier_id': '', 'carrier_name': 'Dalli', 'cod_omr': '5.00'});
    expect(available.match(row), isNull);
    expect(ImportCompanies.unassigned(row), isFalse);
  });

  testWidgets(
      'unavailable printed carrier remains visible inside its service picker',
      (tester) async {
    tester.view.physicalSize = const Size(1840, 1120);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final review = _sheet(1);
    review.rows.first
        .edit({'carrier_name': 'Dalli', 'phone': '00968 9123–4567'});
    await tester.pumpWidget(MaterialApp(
        home: ExcelImportScreen(review,
            loc: loc[false]!,
            client: _Api(),
            choosePlace: (_) {},
            replaceFile: () {},
            onContinue: () => fail('Unavailable company cannot submit'))));
    await tester.pumpAndSettle();
    expect(find.text('91234567'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('import-service-2')),
            matching: find.text('Dalli')),
        findsOneWidget);
    expect(find.text('Continue to payment'), findsNothing);
    expect(review.rows.single['carrier_id'], isEmpty);
  });

  test('use a unique directory-backed column even if its title is missing', () {
    final companies = ImportCompanies(const [
      ImportRate(1, 'Dalli Delivery LLC', 'standard', null, true, 2000, 24),
      ImportRate(2, 'Mshwaar Express', 'standard', null, true, 2000, 24),
    ]);
    OrderSheet table(String title) => OrderSheet([
          ExcelRow(1, {
            'A': 'From',
            'B': 'To',
            'C': 'Phn No',
            if (title.isNotEmpty) 'D': title
          }),
          const ExcelRow(2, {
            'A': 'Nizwa',
            'B': 'Seeb',
            'C': '00968 ٩١٢٣-٤٥٦٧',
            'D': 'Dalli'
          }),
          const ExcelRow(3, {'A': 'Muscat', 'B': 'Sohar'}),
          const ExcelRow(
              4, {'A': 'Seeb', 'B': 'Nizwa', 'C': '91234568', 'D': 'Mshwaar'}),
        ]);
    for (final title in ['', 'Assigned fleet', 'Distribution']) {
      final review = ExcelReview(table(title));
      final column = companies.carrierColumn(review.sheet);
      expect(column, 'D', reason: title);
      review.rows.last.edit({'phone': '95556666'});
      review.applySuggestions({column!: 'carrier_name'});
      expect(review.rows.map((r) => companies.match(r)?.id), [1, null, 2]);
      expect(review.rows.last['phone'], '95556666');
      expect(review.rows[1]['phone'], isEmpty);
    }
    for (final title in [
      'Merchant company',
      'Billing company',
      'Pickup company',
      'Notes'
    ]) {
      expect(companies.carrierColumn(table(title)), isNull);
    }
  });
}
