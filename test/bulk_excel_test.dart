import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:flutter_test/flutter_test.dart';

const _sheet = 'xl/worksheets/sheet1.xml';

Uint8List _workbook(String rows, {bool arabic = false, String? shared}) {
  const en = [
    'name',
    'phone',
    'address',
    'contents',
    'latitude',
    'longitude',
    'cod_omr',
    'service',
    'carrier_id',
    'branch_id'
  ];
  const ar = [
    'اسم المستلم',
    'رقم الهاتف',
    'عنوان التوصيل',
    'محتويات الشحنة',
    'خط العرض',
    'خط الطول',
    'مبلغ التحصيل بالريال العماني',
    'نوع الخدمة',
    'رقم شركة التوصيل',
    'رقم الفرع'
  ];
  final header = (arabic ? ar : en)
      .indexed
      .map((e) =>
          '<c r="${String.fromCharCode(65 + e.$1)}1" t="str"><v>${e.$2}</v></c>')
      .join();
  final workbook = Archive();
  workbook.addFile(ArchiveFile.string('[Content_Types].xml', '<Types/>'));
  workbook.addFile(ArchiveFile.string('xl/workbook.xml',
      '<workbook><sheets><sheet name="Orders" sheetId="1"/></sheets></workbook>'));
  workbook.addFile(ArchiveFile.string(_sheet,
      '<worksheet><sheetData><row r="1">$header</row>$rows</sheetData></worksheet>'));
  if (shared != null) {
    workbook.addFile(ArchiveFile.string('xl/sharedStrings.xml', shared));
  }
  return ZipEncoder().encodeBytes(workbook);
}

String _row(int index, {String phone = '91234567', String more = ''}) =>
    '<row r="$index"><c r="A$index" t="inlineStr"><is><t>Ali $index</t></is></c>'
    '<c r="B$index" t="n"><v>$phone</v></c>'
    '<c r="C$index" t="inlineStr"><is><t>Muscat, Building $index</t></is></c>'
    '<c r="D$index" t="inlineStr"><is><t>Books</t></is></c>$more</row>';

void main() {
  test('headings alone cannot be booked', () {
    expect(() => parseBulkExcel(_workbook('')), throwsFormatException);
  });

  for (final count in [1, 100, 200]) {
    test('imports all $count orders in row order', () {
      final file = _workbook(List.generate(count, (i) => _row(i + 2)).join());
      final orders = parseBulkExcel(file);
      expect(orders.length, count);
      expect(orders.first.phone, '+96891234567');
      expect(orders.last.name, 'Ali ${count + 1}');
      expect(orders.last.row, count + 1);
      expect(orders.last.service, 'standard');
      expect(orders.last.codAmount, isNull);
    });
  }

  test('Arabic headers, shared strings, rich text, coordinates, COD and IDs',
      () {
    final bytes = _workbook('''
<row r="4">
 <c r="A4" t="s"><v>0</v></c>
 <c r="B4" t="inlineStr"><is><t>+٩٦٨ ٩١٢٣ ٤٥٦٧</t></is></c>
 <c r="C4" t="inlineStr"><is><t>مسقط، الخوير</t></is></c>
 <c r="D4" t="inlineStr"><is><t>كتب</t></is></c>
 <c r="E4"><v>23.59</v></c>
 <c r="F4"><v>58.42</v></c>
 <c r="G4"><v>12.5</v></c>
 <c r="H4" t="inlineStr"><is><t>VIP</t></is></c>
 <c r="I4"><v>1</v></c>
 <c r="J4"><v>9</v></c>
</row>''',
        arabic: true,
        shared: '<sst><si><r><t>علي </t></r><r><t>أحمد</t></r></si></sst>');
    final order = parseBulkExcel(bytes).single;
    expect(order.name, 'علي أحمد');
    expect(order.phone, '+96891234567');
    expect(order.address, 'مسقط، الخوير');
    expect(order.contents, 'كتب');
    expect(order.latitude, 23.59);
    expect(order.longitude, 58.42);
    expect(order.codAmount, '12.500');
    expect(order.service, 'vip');
    expect(order.carrierId, 1);
    expect(order.branchId, 9);
  });

  test('reports actual Excel row in both languages and never skips bad rows',
      () {
    final file = _workbook(_row(2) + _row(19, phone: '123456'));
    for (final ar in [true, false]) {
      expect(
          () => parseBulkExcel(file, arabic: ar),
          throwsA(isA<FormatException>().having(
              (e) => e.message, 'row', startsWith(ar ? 'الصف 19' : 'Row 19'))));
    }
  });

  test('preserves whole numeric phone cells and rejects negatives', () {
    for (final raw in ['91234567.0', '9.6891234567E+10']) {
      final file = _workbook(_row(2, phone: raw));
      expect(parseBulkExcel(file).single.phone, '+96891234567');
    }
    final invalid = _workbook(_row(2, phone: '-91234567'));
    expect(() => parseBulkExcel(invalid), throwsFormatException);
  });

  test('over-limit sheets fail as a whole', () {
    final file = _workbook(List.generate(201, (i) => _row(i + 2)).join());
    expect(() => parseBulkExcel(file), throwsFormatException);
  });

  test('rejects missing longitude, invalid COD and formula cells', () {
    for (final field in [
      '<c r="E2"><v>23.5</v></c>',
      '<c r="G2"><v>1.001</v></c>',
      '<c r="G2"><f>SUM(1,2)</f><v>3</v></c>',
      '<c r="I2"><v>-1</v></c>',
    ]) {
      final file = _workbook(_row(2, more: field));
      expect(() => parseBulkExcel(file), throwsFormatException);
    }
  });

  test('rejects oversized, compressed oversized and non-workbook data', () {
    final expanded = _workbook(_row(2), shared: ' ' * (bulkExcelMaxBytes + 1));
    for (final file in [
      Uint8List(10),
      Uint8List(bulkExcelMaxBytes + 1),
      expanded
    ]) {
      expect(() => parseBulkExcel(file), throwsFormatException);
    }
  });
}
