import 'package:archive/archive.dart';
import 'package:delivery_portal/features/masar_ai/data/cloud_chat.dart';
import 'package:delivery_portal/features/masar_ai/data/excel_headings.dart';
import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/excel_import_screen.dart';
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
    expect(orders.first.codAmount, '12.500');
    expect(orders.last.codAmount, isNull);
    expect(orders.last.contents, 'Books');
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

  for (final ar in [false, true]) {
    testWidgets(
        'correct an invalid phone without losing any orders on a small screen ($ar)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final ai = _AI();
      final book = _sheet([
        ['Dispatch'],
        ['Name', 'Phone', 'Product', 'Address'],
        ['Ali', '91234567', 'Books', 'Seeb'],
        ['Salma', '1234', 'Pens', 'Sohar']
      ]);
      List<BulkOrder>? result;
      await tester.pumpWidget(MaterialApp(
          home: Builder(
              builder: (context) => Scaffold(
                  body: TextButton(
                      onPressed: () async {
                        result = await Navigator.push<List<BulkOrder>>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => Directionality(
                                    textDirection: ar
                                        ? TextDirection.rtl
                                        : TextDirection.ltr,
                                    child: ExcelImportScreen(book,
                                        arabic: ar, createChat: () => ai))));
                      },
                      child: const Text('Open'))))));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar ? 'استخدام 2 طلب' : 'Use 2 orders'));
      await tester.pumpAndSettle();
      expect(find.text(ar ? 'تحقق من الصف 4' : 'Check row 4'), findsOneWidget);
      final phone = find
          .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextFormField))
          .at(1);
      await tester.enterText(phone, '98765432');
      await tester.tap(find.text(ar ? 'تحقق مجدداً' : 'Check again'));
      await tester.pumpAndSettle();
      expect(result!.length, 2);
      expect(result!.last.phone, '+96898765432');
      expect(result!.first.name, 'Ali');
      expect(ai.sent, isEmpty);
    });
  }

  testWidgets(
      'optional AI requires confirmation and sends only unmatched headings',
      (tester) async {
    final ai = _AI();
    final book = _sheet([
      ['Person receiving', 'Phone', 'Address', 'Contents'],
      ['Recipient Private', '98765432', 'Seeb, House 83', 'Private parcel']
    ]);
    await tester.pumpWidget(MaterialApp(
        home: ExcelImportScreen(book, arabic: false, createChat: () => ai)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask AI about unmatched columns'));
    await tester.pumpAndSettle();
    expect(ai.sent, isEmpty);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(ai.sent, isEmpty);
    await tester.tap(find.text('Ask AI about unmatched columns'));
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
    expect(find.textContaining('4 matched'), findsOneWidget);
  });
}
