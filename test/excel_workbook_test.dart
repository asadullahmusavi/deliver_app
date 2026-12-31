import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:delivery_portal/features/new_shipment/data/excel_workbook.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _xlsx(
  String rows, {
  String before = '',
  String after = '',
  String target = '/xl/worksheets/sheet3.xml',
  Map<String, String> extras = const {},
}) {
  final archive = Archive();
  final parts = {
    '[Content_Types].xml': '<Types/>',
    'xl/workbook.xml': '''
<workbook xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="Orders" sheetId="9" r:id="rId8"/>
    <sheet name="Internal" state="veryHidden" sheetId="1" r:id="rId2"/>
    <sheet name="الطلبات" sheetId="2" r:id="rId5"/>
  </sheets>
</workbook>''',
    'xl/_rels/workbook.xml.rels': '''
<Relationships>
  <Relationship Id="rId2" Type="test/worksheet" Target="worksheets/sheet2.xml"/>
  <Relationship Id="rId5" Type="test/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId8" Type="test/worksheet" Target="$target"/>
</Relationships>''',
    'xl/worksheets/sheet1.xml':
        '<worksheet><sheetData><row r="5"><c r="A5" t="s"><v>0</v></c></row></sheetData></worksheet>',
    'xl/worksheets/sheet2.xml':
        '<worksheet><sheetData><row r="1"><c r="A1"><f>1+1</f></c></row></sheetData></worksheet>',
    'xl/worksheets/sheet3.xml':
        '<worksheet>$before<sheetData>$rows</sheetData>$after</worksheet>',
    'xl/sharedStrings.xml':
        '<sst><si><r><t>اسم </t></r><r><t>العميل</t></r></si></sst>',
    ...extras,
  };
  parts.forEach(
      (path, value) => archive.addFile(ArchiveFile.string(path, value)));
  return ZipEncoder().encodeBytes(archive);
}

void main() {
  test('visible names follow workbook order and use the selected relationship',
      () {
    final book = ExcelWorkbook.open(_xlsx('''
<row r="2"><c r="a2" t="inlineStr"><is><t>  Store export  </t></is></c></row>
<row r="3"><c r="A3" t="str"><v> </v></c></row>
<row r="7">
  <c r="B7" t="s"><v>0</v></c>
  <c r="aa7" t="inlineStr"><is><r><t>Mobile </t></r><r><t>number</t></r></is></c>
</row>
<row r="20">
  <c r="B20" t="str"><v>Ali</v></c>
  <c r="AA20" t="n"><v>9.6891234567E+10</v></c>
  <c r="AB20"><v>9.050</v></c>
</row>''', after: '<mergeCells><mergeCell ref="A2:AC2"/></mergeCells>'));
    expect(book.sheetNames, ['Orders', 'الطلبات']);
    expect(book.read(1).single.cells, {'A': 'اسم العميل'});
    final rows = book.read(0);
    expect(rows.map((row) => row.number), [2, 7, 20]);
    expect(rows.first.cells, {'A': 'Store export'});
    expect(rows[1].cells, {'B': 'اسم العميل', 'AA': 'Mobile number'});
    expect(rows.last.cells, {'B': 'Ali', 'AA': '96891234567', 'AB': '9.050'});
    expect(book.read(1).single.number, 5);
    expect(() => book.read(2), throwsFormatException);
  });

  test('an empty tab remains selectable without reading another sheet', () {
    final workbook = ExcelWorkbook.open(_xlsx(''));
    expect(workbook.read(0), isEmpty);
    expect(workbook.read(1), hasLength(1));
  });

  test('rejects hidden rows and columns, formulas, and broken references', () {
    const cell = '<c r="A6"><v>91234567</v></c>';
    for (final file in [
      _xlsx('<row r="6" hidden="true">$cell</row>'),
      _xlsx('<row r="6">$cell</row>',
          before: '<cols><col min="1" max="1" hidden="1"/></cols>'),
      _xlsx('<row r="6"><c r="A6"><f>1+1</f><v>2</v></c></row>'),
      _xlsx('<row r="6">$cell<c r="a6"><v>2</v></c></row>'),
      _xlsx('<row r="7">$cell</row>'),
      _xlsx('<row r="6"><c r="XFE6"><v>4</v></c></row>'),
      _xlsx('', target: 'https://example.invalid/orders.xml'),
      _xlsx('', extras: {'xl/vbaProject.bin': 'macros'}),
    ]) {
      expect(() => ExcelWorkbook.open(file).read(0), throwsFormatException);
    }
  });

  test('errors use worksheet row numbers without including customer data', () {
    for (final arabic in [true, false]) {
      final book = ExcelWorkbook.open(
        _xlsx('<row r="99" hidden="1"><c r="A99"><v>91234567</v></c></row>'),
        arabic: arabic,
      );
      expect(
          () => book.read(0),
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'row',
                  startsWith(arabic ? 'الصف 99' : 'Row 99'))
              .having(
                  (e) => e.message, 'private', isNot(contains('91234567')))));
    }
    final broken = ExcelWorkbook.open(
        _xlsx('<row r="1"><c r="A1" t="s"><v>Private text</v></c></row>'));
    expect(
        () => broken.read(0),
        throwsA(isA<FormatException>().having(
            (e) => e.message, 'private', isNot(contains('Private text')))));
  });

  test('enforces limits before returning any partial rows', () {
    final rows = List.generate(
            501, (i) => '<row r="${i + 1}"><c r="A${i + 1}"><v>1</v></c></row>')
        .join();
    final wide = List.generate(129, (i) {
      final first = String.fromCharCode(65 + i ~/ 26);
      final second = String.fromCharCode(65 + i % 26);
      return '<c r="$first${second}1"><v>1</v></c>';
    }).join();
    for (final file in [
      _xlsx(rows),
      _xlsx('<row r="1">$wide</row>'),
      _xlsx('<row r="1"><c r="A1" t="str"><v>${'a' * 2049}</v></c></row>'),
      _xlsx('',
          extras: {'xl/sharedStrings.xml': 'z' * (bulkExcelMaxBytes + 1)}),
    ]) {
      expect(() => ExcelWorkbook.open(file).read(0), throwsFormatException);
    }
  });
}
