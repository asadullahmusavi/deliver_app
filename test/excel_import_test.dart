import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:archive/archive.dart';
import 'package:delivery_portal/features/masar_ai/data/cloud_chat.dart';
import 'package:delivery_portal/features/masar_ai/data/excel_headings.dart';
import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/excel_import_screen.dart';
import 'package:delivery_portal/features/new_shipment/data/excel_review.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _AI implements ChatApi {
  final sent = <String>[];
  bool closed = false;
  @override
  bool get configured => true;
  @override
  Future<String> reply(String prompt, List<ChatTurn> history,
      {required bool arabic, bool voice = false}) async {
    expect(history, isEmpty);
    expect(prompt.length, lessThanOrEqualTo(CloudChat.maxInput));
    sent.add(prompt);
    return '```json\n{"A":"name","B":"contents","C":"cod_omr","H":"phone"}\n```';
  }

  @override
  void close() => closed = true;
}

ExcelWorkbook _sheet(List<List<String>> rows) {
  final zip = Archive();
  void part(String name, String xml) =>
      zip.addFile(ArchiveFile.string(name, xml));
  part('[Content_Types].xml', '<Types/>');
  part('xl/workbook.xml',
      '<workbook><sheets><sheet name="Orders" sheetId="1"/></sheets></workbook>');
  final data = StringBuffer();
  for (final (i, values) in rows.indexed) {
    data.write('<row r="${i + 1}">');
    for (final (j, value) in values.indexed) {
      data.write(
          '<c t="str" r="${String.fromCharCode(65 + j)}${i + 1}"><v>$value</v></c>');
    }
    data.write('</row>');
  }
  part('xl/worksheets/sheet1.xml',
      '<worksheet><sheetData>$data</sheetData></worksheet>');
  return ExcelWorkbook.open(ZipEncoder().encodeBytes(zip));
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
  test(
      '200 mixed-language store rows preserve COD and recipients in arbitrary columns',
      () {
    final sheet = OrderSheet(_sheet([
      ['Orders for Thursday'],
      [],
      [
        'Invoice',
        'Mobile no',
        'الولاية',
        'Shipping First Name',
        'Shipping Last Name',
        'Shipping Address1',
        'Shipping Address2',
        'اسم المنتج',
        'COD (OMR)',
        'Order total'
      ],
      for (var i = 0; i < 200; i++)
        [
          'ID$i',
          '${91000000 + i}',
          'Sohar',
          'Ali',
          '$i',
          'Way $i',
          'Villa 3',
          'Books',
          i.isEven ? '12.50 OMR' : '0',
          '120'
        ],
    ]).read(0));
    expect(sheet.rows[sheet.header].number, 3);
    final orders = sheet.orders();
    expect(orders.length, 200);
    expect(orders.last.row, 203);
    expect(orders.last.phone, '+96891000199');
    expect(orders.last.name, 'Ali 199');
    expect(orders.last.address, 'Sohar, Way 199, Villa 3');
    expect(orders.last.city, 'Sohar');
    expect(orders.first.codAmount, '12.500');
    expect(orders.last.codAmount, isNull);
    expect(orders.last.contents, 'Books');
  });

  test('City and area stay separate and a changed address clears stale labels',
      () {
    final sheet = OrderSheet(_sheet([
      ['Name', 'Phone', 'City', 'Area', 'Address', 'Contents'],
      ['Omar', '91234567', 'Bawshar', 'Al Khuwair', 'Gate 10', 'Cards']
    ]).read(0));
    final draft = ExcelReview(sheet);
    final row = draft.orders().single;
    expect(row.city, 'Bawshar');
    expect(row.area, 'Al Khuwair');
    expect(row.address, 'Al Khuwair, Bawshar, Gate 10');
    draft.edit(draft.rows.single, {'address': 'Nizwa'});
    expect(draft.orders().single.city, isNull);
    expect(draft.orders().single.area, isNull);
  });

  test('a second phone requires a decision, extra prices do not create COD',
      () {
    final sheet = OrderSheet(_sheet([
      ['Customer', 'Phone', 'WhatsApp', 'Address', 'Amount'],
      ['Ali', '91234567', '98765432', 'Seeb', '200']
    ]).read(0));
    expect(() => sheet.orders(defaultContents: 'Cards'), throwsFormatException);
    sheet.mapping.remove('B');
    expect(() => sheet.orders(), throwsFormatException);
    final order = sheet.orders(defaultContents: 'Cards').single;
    expect(order.contents, 'Cards');
    expect(order.phone, '+96898765432');
    expect(order.codAmount, isNull);
  });

  test('manual mapping handles a sheet with no headings and preserves row one',
      () {
    final sheet = OrderSheet(_sheet([
      ['Huda', 'صحار', '+٩٦٨ ٩١٢٣ ٤٥٦٧'],
      ['Salma', 'مسقط', '92345678']
    ]).read(0));
    expect(sheet.header, -1);
    expect(sheet.mapping, {'C': 'phone'});
    sheet.mapping.addAll({'A': 'name', 'B': 'address'});
    final orders = sheet.orders(defaultContents: 'Shirts');
    expect(orders.first.name, 'Huda');
    expect(orders.first.phone, '+96891234567');
    expect(orders.last.row, 2);
  });

  test('assistant only matches requested labels, never amounts or new columns',
      () async {
    final ai = _AI();
    final headings = ExcelHeadings({
      'A': 'Deliver to',
      'B': 'Parcel details',
      'C': 'Auxiliary',
      'D': '+96891234567',
      'E': 'Total',
      'F': 'a@example.org'
    });
    expect(headings.labels.keys, unorderedEquals(['A', 'B', 'C']));
    expect(await headings.suggest(ai), {'A': 'name', 'B': 'contents'});
    expect(ai.sent.single, isNot(contains('91234567')));
    expect(ai.sent.single, isNot(contains('example.org')));
  });

  ExcelReview load(List<List<String>> rows, {bool arabic = false}) =>
      ExcelReview(OrderSheet(_sheet(rows).read(0), arabic: arabic),
          initialPickup: const Place('Shop', LatLng(23.58, 58.39)));

  Widget screen(ExcelReview review, _AI ai,
          {VoidCallback? proceed}) =>
      MaterialApp(
          home: Directionality(
              textDirection:
                  review.sheet.arabic ? TextDirection.rtl : TextDirection.ltr,
              child: ExcelImportScreen(review,
                  loc: loc[review.sheet.arabic]!,
                  onContinue: proceed ?? () {},
                  choosePlace: (_) {},
                  replaceFile: () {},
                  createChat: () => ai)));

  test('200 orders keep blanks and all existing values until ready to pay', () {
    final review = load([
      [
        'Name',
        'Phone',
        'City',
        'Product',
        'Quantity',
        'Amount',
        'Delivery instructions',
        'COD (OMR)',
        'Service'
      ],
      for (var i = 1; i <= 200; i++)
        [
          'Buyer $i',
          i == 200 ? '' : '${91000000 + i}',
          'Sohar',
          i.isEven ? '' : 'Soap',
          '2',
          '109',
          'Call before arrival',
          i == 1 ? '2.7' : '',
          'vip'
        ],
    ]);
    expect(review.rows.length, 200);
    expect(
        review.rows.last.problems.keys, unorderedEquals(['phone', 'contents']));
    review.fillContents('Shoes');
    expect(review.rows.last.problems.keys, ['phone']);
    expect(review.orders, throwsFormatException);
    review.edit(review.rows.last, {'phone': '98765432'});
    final orders = review.orders();
    expect(orders.first.contents, 'Soap × 2');
    expect(orders.first.codAmount, '2.700');
    expect(orders.first.address, 'Sohar, Call before arrival');
    expect(orders.last.name, 'Buyer 200');
    expect(orders.last.contents, 'Shoes × 2');
    expect(orders.last.codAmount, isNull);
    expect(orders.last.service, 'vip');
    expect(review.rows.last.extra.values, ['109']);
  });

  test(
      'entirely absent fields and custom labels can be completed from each source row',
      () {
    final review = load([
      ['Phone', 'Subscriber', 'Package type'],
      ['91234567', 'Ali', 'Book'],
      ['91234568', 'Salma', 'Hat']
    ]);
    expect(review.rows.first.problems.keys,
        unorderedEquals(['name', 'address', 'contents']));
    review.edit(review.rows.last, {'contents': 'New value'});
    review.fillFrom('name', 'B');
    review.fillFrom('contents', 'C');
    review.fillFrom('cod_omr', 'A');
    expect(review.rows.last['contents'], 'New value');
    expect(review.rows.first['contents'], 'Book');
    expect(review.rows.last['name'], 'Salma');
    expect(review.rows.first['cod_omr'], '');
    expect(review.incomplete(review.rows.last), isTrue);
    for (final row in review.rows) {
      review.selectPin(row, const Place('Shop', LatLng(23.6, 58.41)));
    }
    expect(review.orders().first.address, 'Shop');
    expect(review.rows.any(review.incomplete), isFalse);
  });

  test(
      'city, street, building and origin details survive edits, address changes refresh pin',
      () {
    final review = load([
      [
        'Phone',
        'Name',
        'Delivery address',
        'Building',
        'Area',
        'City',
        'Governorate',
        'Product',
        'Pickup address',
        'Sender name',
        'Sender mobile',
        'GPS'
      ],
      [
        '91234567',
        'Ali',
        'Way 33',
        'Villa 2',
        'Al Khuwair',
        'Bawshar',
        'Muscat',
        'Book',
        'Sohar',
        'Shop',
        '+968 92345678',
        'https://maps.google.com/?q=23.59,58.42'
      ],
    ]);
    final row = review.rows.single;
    expect(review.common('pickup_address'), 'Sohar');
    expect(review.common('pickup_name'), 'Shop');
    expect(review.contactPhone, '92345678');
    expect(review.orders().single.address,
        'Al Khuwair, Bawshar, Muscat, Way 33, Villa 2');
    expect(review.pins[row.row], const LatLng(23.59, 58.42));
    review.edit(row, {'phone': '92888888'});
    expect(review.pins[row.row], const LatLng(23.59, 58.42));
    review.edit(row, {'address': 'Salalah'});
    expect(review.pins[row.row], isNot(const LatLng(23.59, 58.42)));
    expect(review.orders().single.latitude, isNull);
  });

  test(
      'name-only files are editable, conflicting numbers require an explicit choice',
      () {
    final names = load([
      ['Name'],
      ['Ali'],
      ['Aisha']
    ]);
    expect(names.rows.length, 2);
    expect(names.rows.last['name'], 'Aisha');
    final review = load([
      ['Name', 'Phone', 'WhatsApp', 'Address', 'Item', 'COD'],
      ['Ali', '91234567', '92345678', 'Sohar', 'Book', '10.001'],
      ['Salma', '92222222', '+96892222222', 'Sohar', 'Book', ''],
    ]);
    expect(
        review.rows.first.problems.keys, unorderedEquals(['phone', 'cod_omr']));
    expect(review.rows.first.choices('phone'), ['91234567', '92345678']);
    expect(review.rows.last.problems, isEmpty);
    review.edit(review.rows.first, {'phone': '92345678', 'cod_omr': '10.5'});
    expect(review.orders().first.codAmount, '10.500');
  });

  test(
      'same first and family names, title rows and invalid punctuation are kept for review',
      () {
    final review = load([
      ['Products'],
      ['First Name', 'Last Name', 'Phone', 'Item', 'Address'],
      ['Mohammed', 'Mohammed', '()', 'Pens', 'Muscat, Road 23, 58'],
    ]);
    final row = review.rows.single;
    expect(row['name'], 'Mohammed Mohammed');
    expect(row.problems.keys, ['phone']);
    expect(row['latitude'], isEmpty);
    expect(review.orders, throwsFormatException);
  });

  test(
      'filling a missing address keeps an explicit pin and the existing GPS values',
      () {
    final review = load([
      ['Name', 'Phone', 'Item', 'Latitude', 'Longitude'],
      ['Ali', '91234567', 'Book', '23.593', '58.401'],
    ]);
    final row = review.rows.single;
    expect(row.problems.keys, ['address']);
    review.edit(row, {'address': 'Way 20, house 3'});
    expect(review.pins[row.row], const LatLng(23.593, 58.401));
    expect(review.orders().single.longitude, 58.401);
    expect(review.approximate, isEmpty);
  });

  test(
      'dedicated governorate cells disambiguate addresses and map links are preserved',
      () {
    final review = load([
      ['Name', 'Phone', 'Item', 'City', 'Governorate', 'Map link'],
      ['Ali', '91234567', 'Book', 'Seeb', 'Muscat', ''],
      [
        'Huda',
        '91234568',
        'Pens',
        'Seeb',
        'Muscat',
        'https://maps.app.goo.gl/ABCD?x=1'
      ],
    ]);
    expect(review.pins[review.rows.first.row], const LatLng(23.670, 58.189));
    expect(review.rows.last.shortLink, 'https://maps.app.goo.gl/ABCD');
    expect(review.needsPin(review.rows.last), isTrue);
    expect(review.rows.last.extra.values.single, contains('ABCD'));
  });

  test(
      'a headerless contact list uses known towns and preserves missing phones',
      () {
    final review = load([
      ['Ali', 'Sohar', '91234567'],
      ['Maryam', 'Salalah', ''],
    ]);
    expect(review.rows.first['name'], 'Ali');
    expect(review.rows.first['address'], 'Sohar');
    expect(review.rows.first.problems.keys, ['contents']);
    expect(review.rows.last['address'], 'Salalah');
    expect(
        review.rows.last.problems.keys, unorderedEquals(['phone', 'contents']));
    expect(review.rows.last.row, 2);
  });

  testWidgets(
      'a missing phone never suggests an invoice, total or unrelated text',
      (tester) async {
    final review = load([
      ['Name', 'Address', 'Product', 'Invoice', 'Order total', 'Internal note'],
      ['Aisha', 'Sohar', 'Notebook', '91234567', '130', 'Fragile'],
    ]);
    await tester.pumpWidget(screen(review, _AI()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete order 1'));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(TextFormField)),
        findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
    expect(review.rows.single.extra.values,
        containsAll(['91234567', '130', 'Fragile']));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  for (final ar in [false, true]) {
    testWidgets('Review asks only for the bad phone on a small screen ($ar)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final ai = _AI();
      final review = load([
        ['Dispatch'],
        ['Name', 'Phone', 'Product', 'Address'],
        ['Ali', '91234567', 'Books', 'Sohar'],
        ['Salma', '1234', 'Pens', 'Sohar'],
      ], arabic: ar);
      List<BulkOrder>? result;
      await tester.pumpWidget(
          screen(review, ai, proceed: () => result = review.orders()));
      await tester.pumpAndSettle();
      expect(find.text(ar ? 'مراجعة الطلب' : 'Review order'), findsOneWidget);
      expect(find.textContaining('Ignore'), findsNothing);
      expect(find.textContaining('matched'), findsNothing);
      await tester.tap(find.text(ar ? 'أكمل الطلب 2' : 'Complete order 2'));
      await tester.pumpAndSettle();
      expect(result, isNull);
      expect(
          find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextFormField)),
          findsOneWidget);
      expect(find.text('1234'), findsWidgets);
      await tester.enterText(
          find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextFormField)),
          '98765432');
      await tester.tap(find.text(ar ? 'حفظ' : 'Save'));
      await tester.pumpAndSettle();
      await tester
          .tap(find.text(ar ? 'المتابعة للدفع' : 'Continue to payment'));
      await tester.pumpAndSettle();
      expect(result!.length, 2);
      expect(result!.last.phone, '+96898765432');
      expect(result!.first.name, 'Ali');
      expect(ai.sent, isEmpty);
    });
  }

  testWidgets(
      'shared description applies only to blanks, including offscreen orders',
      (tester) async {
    final review = load([
      ['Name', 'Phone', 'Destination city', 'Item'],
      for (var i = 0; i < 105; i++)
        ['Customer $i', '${91000000 + i}', 'Sohar', i == 1 ? 'Tea' : ''],
    ]);
    await tester.pumpWidget(screen(review, _AI()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fill blank descriptions'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(TextFormField)),
        'Coffee');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(review.orders()[1].contents, 'Tea');
    expect(review.orders().last.contents, 'Coffee');
    expect(find.text('Continue to payment'), findsOneWidget);
  });

  testWidgets(
      'optional AI requires confirmation and sends only unfamiliar headings',
      (tester) async {
    final ai = _AI();
    final review = load([
      ['Person receiving', 'Phone', 'Address', 'Contents'],
      ['Recipient Private', '98765432', 'Seeb, House 83', 'Private parcel']
    ]);
    await tester.pumpWidget(screen(review, ai));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find details with Masar AI'));
    await tester.pumpAndSettle();
    expect(ai.sent, isEmpty);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(ai.sent, isEmpty);
    await tester.tap(find.text('Find details with Masar AI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send headings'));
    await tester.pumpAndSettle();
    expect(ai.closed, isTrue);
    expect(ai.sent.single, contains('Person receiving'));
    for (final sensitive in [
      '98765432',
      'Recipient Private',
      'House 83',
      'Private parcel'
    ]) {
      expect(ai.sent.single, isNot(contains(sensitive)));
    }
    expect(review.orders().single.name, 'Recipient Private');
    expect(review.orders().single.contents, 'Private parcel');
    expect(review.orders().single.codAmount, isNull);
  });
}
