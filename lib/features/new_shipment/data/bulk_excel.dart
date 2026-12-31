import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../domain/checkout_input.dart';
import 'cash_checkout.dart';

const int bulkExcelMaxBytes = 4 * 1024 * 1024;
const int bulkExcelMaxOrders = 200;

class BulkOrder {
  const BulkOrder({
    required this.row,
    required this.name,
    required this.phone,
    required this.address,
    required this.contents,
    required this.service,
    this.latitude,
    this.longitude,
    this.codAmount,
    this.carrierId,
    this.branchId,
  });

  final int row;
  final String name, phone, address, contents, service;
  final double? latitude, longitude;
  final String? codAmount;
  final int? carrierId, branchId;
}

const _columns = {
  'name': 'اسم المستلم',
  'phone': 'رقم الهاتف',
  'address': 'عنوان التوصيل',
  'contents': 'محتويات الشحنة',
  'latitude': 'خط العرض',
  'longitude': 'خط الطول',
  'cod_omr': 'مبلغ التحصيل بالريال العماني',
  'service': 'نوع الخدمة',
  'carrier_id': 'رقم شركة التوصيل',
  'branch_id': 'رقم الفرع',
};

const _aliases = {
  'recipient_name': 'name',
  'customer_name': 'name',
  'الاسم': 'name',
  'اسم العميل': 'name',
  'phone_number': 'phone',
  'recipient_phone': 'phone',
  'mobile': 'phone',
  'الهاتف': 'phone',
  'رقم الجوال': 'phone',
  'delivery_address': 'address',
  'العنوان': 'address',
  'description': 'contents',
  'shipment_description': 'contents',
  'الوصف': 'contents',
  'وصف الشحنة': 'contents',
  'lat': 'latitude',
  'lng': 'longitude',
  'lon': 'longitude',
  'cod': 'cod_omr',
  'cod_amount': 'cod_omr',
  'cod_amount_omr': 'cod_omr',
  'مبلغ التحصيل': 'cod_omr',
  'service_type': 'service',
  'delivery_company_id': 'carrier_id',
};

/// Reads spreadsheet values on this device. No files, formulas or external
/// references are executed, uploaded or sent to the assistant.
List<BulkOrder> parseBulkExcel(Uint8List bytes, {bool arabic = false}) {
  try {
    return _Workbook(arabic).read(bytes);
  } on _SheetError catch (error) {
    throw FormatException(error.message);
  } catch (_) {
    // Parsing exceptions can contain customer data or raw file contents.
    throw FormatException(arabic
        ? 'تعذّر فتح الملف. استخدم قالب Excel بصيغة ‎.xlsx من دون كلمة مرور.'
        : 'Cannot read the file. Use the Excel .xlsx template without a password.');
  }
}

class _SheetError implements Exception {
  const _SheetError(this.message);
  final String message;
}

class _Workbook {
  _Workbook(this.arabic);
  final bool arabic;
  final _shared = <String>[];
  final _headers = <String, String>{};
  int _row = 0;

  Never _fail(String en, String ar) {
    final prefix = _row == 0 ? '' : (arabic ? 'الصف $_row — ' : 'Row $_row — ');
    throw _SheetError(prefix + (arabic ? ar : en));
  }

  List<BulkOrder> read(Uint8List bytes) {
    if (bytes.length > bulkExcelMaxBytes) {
      _fail('Maximum file size is 4 MB.', 'الحد الأقصى لحجم الملف 4 ميغابايت.');
    }
    // Inspect the directory before inflating anything. archive >= 4.8.3
    // enforces each entry's declared size during decompression.
    final entries = <String, ZipFileHeader>{};
    var total = 0;
    final input = InputMemoryStream(bytes, byteOrder: ByteOrder.littleEndian);
    for (final h in ZipDirectory().headers(input, verify: true)) {
      final path = h.filename;
      total += h.uncompressedSize;
      if (entries.length >= 128 ||
          h.uncompressedSize < 0 ||
          h.uncompressedSize > bulkExcelMaxBytes ||
          total > 3 * bulkExcelMaxBytes ||
          entries.containsKey(path) ||
          h.generalPurposeBitFlag.isOdd ||
          (h.compressionMethod != 0 && h.compressionMethod != 8) ||
          path.toLowerCase().endsWith('.bin') ||
          path.startsWith('xl/externalLinks/')) {
        _fail('Use a smaller workbook without macros or linked files.',
            'استخدم ملفاً أصغر من دون وحدات ماكرو أو روابط خارجية.');
      }
      entries[path] = h;
    }

    XmlElement readXml(String name) {
      final entry = entries[name]!;
      final data = entry.file!.getStream().toUint8List();
      if (data.length != entry.uncompressedSize) {
        throw const FormatException();
      }
      final text = utf8.decode(data);
      if (text.contains('<!DOCTYPE') ||
          text.contains('<!ENTITY') ||
          '<'.allMatches(text).take(40001).length > 40000) {
        throw const FormatException();
      }
      return XmlDocument.parse(text).rootElement;
    }

    final sheets = entries.keys
        .where((name) => RegExp(r'^xl/worksheets/[^/]+\.xml$').hasMatch(name));
    final workbook = readXml('xl/workbook.xml');
    final sheet = _children(_children(workbook, 'sheets').single, 'sheet');
    if (!entries.containsKey('[Content_Types].xml') ||
        sheets.length != 1 ||
        sheet.length != 1 ||
        (sheet.single.getAttribute('state') ?? 'visible') != 'visible') {
      _fail('Use one visible worksheet for all orders.',
          'اجمع كل الطلبات في ورقة عمل واحدة ظاهرة.');
    }
    if (entries.containsKey('xl/sharedStrings.xml')) {
      for (final item in _children(readXml('xl/sharedStrings.xml'), 'si')) {
        _shared.add(_richText(item));
      }
    }
    final page = readXml(sheets.single);
    if (_children(page, 'cols').expand((cols) => _children(cols, 'col')).any(
        (col) => const {'1', 'true'}.contains(col.getAttribute('hidden')))) {
      _fail('Unhide all columns before importing.',
          'أظهر كل الأعمدة قبل الاستيراد.');
    }
    if (_children(page, 'mergeCells').isNotEmpty) {
      _fail(
          'Unmerge cells before importing.', 'ألغِ دمج الخلايا قبل الاستيراد.');
    }
    final orders = <BulkOrder>[];
    final data = _children(page, 'sheetData').single;
    for (final row in _children(data, 'row')) {
      final number = int.parse(row.getAttribute('r')!);
      if (number <= _row || number > 1048576) throw const FormatException();
      _row = number;
      final fields = <String, String>{};
      final seen = <String>{};
      for (final cell in _children(row, 'c')) {
        final ref = cell.getAttribute('r') ?? '';
        final match = RegExp(r'^([A-Z]{1,3})([1-9]\d*)$').firstMatch(ref);
        if (match == null || int.parse(match[2]!) != _row) {
          throw const FormatException();
        }
        final column = match[1]!;
        if (!seen.add(column)) throw const FormatException();
        final value = _cell(cell).trim();
        if (value.isEmpty) continue;
        if (_row == 1) {
          _addHeader(column, value);
          continue;
        }
        final key = _headers[column];
        if (key == null) {
          _fail('Missing header in column $column.',
              'عنوان العمود $column غير موجود.');
        }
        fields[key] = value;
      }
      if (_row == 1) {
        for (final key in _columns.keys.take(4)) {
          if (!_headers.containsValue(key)) {
            _fail('Missing column "$key".', 'العمود «${_columns[key]}» مفقود.');
          }
        }
      }
      if (fields.isEmpty) continue;
      if (const {'1', 'true'}.contains(row.getAttribute('hidden'))) {
        _fail('Unhide or delete this row before importing.',
            'أظهر هذا الصف أو احذفه قبل الاستيراد.');
      }
      if (orders.length >= bulkExcelMaxOrders) {
        _fail('Import up to $bulkExcelMaxOrders orders at once.',
            'يمكن استيراد $bulkExcelMaxOrders طلب بحد أقصى في كل مرة.');
      }
      orders.add(_order(fields));
    }
    if (orders.isEmpty) {
      _row = 0;
      _fail('Add orders below the header row.', 'أضف الطلبات تحت صف العناوين.');
    }
    return List.unmodifiable(orders);
  }

  Iterable<XmlElement> _children(XmlElement node, String tag) =>
      node.childElements.where((child) => child.name.local == tag);

  String _richText(XmlElement item) {
    final value = StringBuffer();
    for (final child in item.childElements) {
      if (child.name.local == 't') value.write(child.innerText);
      if (child.name.local == 'r') {
        for (final text in _children(child, 't')) {
          value.write(text.innerText);
        }
      }
    }
    if (value.length > 2048) {
      _fail('A cell is too long.', 'نص إحدى الخلايا طويل جداً.');
    }
    return value.toString();
  }

  String _cell(XmlElement cell) {
    if (_children(cell, 'f').isNotEmpty) {
      _fail('Paste values instead of formulas.',
          'الصق القيم بدلاً من المعادلات.');
    }
    final value = _children(cell, 'v').singleOrNull?.innerText ?? '';
    switch (cell.getAttribute('t')) {
      case 's':
        return _shared[int.parse(value)];
      case 'inlineStr':
        final item = _children(cell, 'is').singleOrNull;
        return item == null ? '' : _richText(item);
      case 'str':
        return value;
      case 'n':
      case null:
        // Excel may store a whole phone number as 9.6891234567E+10.
        // Expand only exact integers, without rounding any money values.
        final scientific =
            RegExp(r'^(\d)(?:\.(\d{1,14}))?[Ee]\+?0?(\d|1[0-4])$')
                .firstMatch(value);
        if (scientific != null) {
          final fraction =
              (scientific[2] ?? '').replaceFirst(RegExp(r'0+$'), '');
          final exponent = int.parse(scientific[3]!);
          if (fraction.length <= exponent) {
            return scientific[1]! + fraction.padRight(exponent, '0');
          }
        }
        return value.replaceFirst(RegExp(r'\.0+$'), '');
      default:
        _fail('Use only text or numbers.', 'استخدم نصوصاً أو أرقاماً فقط.');
    }
  }

  void _addHeader(String column, String value) {
    final label = value.toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
    final key = _columns.keys.firstWhere(
        (key) => key == label || _columns[key] == value,
        orElse: () => _aliases[label] ?? _aliases[value] ?? '');
    if (key.isEmpty || _headers.containsValue(key)) {
      _fail('Unknown or repeated header in $column. Use the template.',
          'عنوان العمود $column غير معروف أو مكرر. استخدم القالب.');
    }
    _headers[column] = key;
  }

  BulkOrder _order(Map<String, String> fields) {
    String requiredText(String key, int max) {
      final value = fields[key] ?? '';
      if (value.isEmpty || value.runes.length > max) {
        _fail('Enter $key (1–$max characters).',
            'أدخل ${_columns[key]} (من 1 إلى $max حرفاً).');
      }
      return value;
    }

    String digits(String key) => CheckoutInput.decimal(fields[key] ?? '');
    int? id(String key) {
      final text = digits(key);
      if (text.isEmpty) return null;
      if (!RegExp(r'^[1-9]\d{0,14}$').hasMatch(text)) {
        _fail('Enter a positive whole number for $key.',
            'أدخل عدداً صحيحاً موجباً في ${_columns[key]}.');
      }
      return int.parse(text);
    }

    final phone = digits('phone')
        .replaceAll(RegExp(r'[()]'), '')
        .replaceAllMapped(RegExp(r'(\d)-(?=\d)'), (match) => match[1]!);
    if (!CheckoutInput.validPhone(phone)) {
      _fail('Enter an 8-digit Oman phone number, optionally with +968.',
          'أدخل رقم هاتف عمانياً من 8 أرقام مع أو بدون ‎+968.');
    }
    final lat = digits('latitude');
    final lng = digits('longitude');
    final latitude = double.tryParse(lat);
    final longitude = double.tryParse(lng);
    if ((lat.isNotEmpty || lng.isNotEmpty) &&
        (latitude == null ||
            longitude == null ||
            !latitude.isFinite ||
            !longitude.isFinite ||
            latitude < 16 ||
            latitude > 27 ||
            longitude < 51 ||
            longitude > 60)) {
      _fail('Enter both coordinates in Oman or leave both blank.',
          'أدخل الإحداثيين داخل سلطنة عمان أو اتركهما فارغين.');
    }
    final amount = digits('cod_omr');
    String? cod;
    if (amount.isNotEmpty && !RegExp(r'^0+(?:\.0{1,3})?$').hasMatch(amount)) {
      cod = CashCheckout.normalizeGoods(amount);
      if (cod == null) {
        _fail('Enter COD in OMR in steps of 0.010, or leave it blank.',
            'أدخل مبلغ التحصيل بالريال بمضاعفات 0.010 أو اتركه فارغاً.');
      }
    }
    final service = switch (fields['service']?.toLowerCase()) {
      null || 'standard' || 'عادي' || 'قياسي' => 'standard',
      'vip' || 'مميز' || 'سريع' => 'vip',
      _ => _fail('Choose standard or VIP.', 'اختر عادي أو VIP.'),
    };
    return BulkOrder(
      row: _row,
      name: requiredText('name', 64),
      phone: CheckoutInput.phone(phone),
      address: requiredText('address', 255),
      contents: requiredText('contents', 500),
      service: service,
      latitude: latitude,
      longitude: longitude,
      codAmount: cod,
      carrierId: id('carrier_id'),
      branchId: id('branch_id'),
    );
  }
}

/// No example orders are included, so a sample recipient cannot be booked.
Uint8List bulkExcelTemplate({bool arabic = false}) {
  final archive = Archive();
  void part(String path, String content) {
    archive.addFile(ArchiveFile.string(path, content.trim()));
  }

  const main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  const pkg = 'http://schemas.openxmlformats.org/package/2006';
  const rel =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  const mime = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
  part('[Content_Types].xml', '''
<Types xmlns="$pkg/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="xml" ContentType="application/xml"/>
 <Override PartName="/xl/workbook.xml" ContentType="$mime.sheet.main+xml"/>
 <Override PartName="/xl/styles.xml" ContentType="$mime.styles+xml"/>
 <Override PartName="/xl/worksheets/sheet1.xml" ContentType="$mime.worksheet+xml"/>
</Types>''');
  part('_rels/.rels', '''
<Relationships xmlns="$pkg/relationships">
 <Relationship Id="rId1" Type="$rel/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''');
  part('xl/workbook.xml', '''
<workbook xmlns="$main" xmlns:r="$rel">
 <sheets><sheet name="${arabic ? 'الطلبات' : 'Orders'}" sheetId="1" r:id="rId1"/></sheets>
</workbook>''');
  part('xl/_rels/workbook.xml.rels', '''
<Relationships xmlns="$pkg/relationships">
 <Relationship Id="rId1" Type="$rel/worksheet" Target="worksheets/sheet1.xml"/>
 <Relationship Id="rId2" Type="$rel/styles" Target="styles.xml"/>
</Relationships>''');
  part('xl/styles.xml', '''
<styleSheet xmlns="$main">
 <fonts count="2">
  <font><sz val="11"/><name val="Calibri"/></font>
  <font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
 </fonts>
 <fills count="4">
  <fill><patternFill patternType="none"/></fill>
  <fill><patternFill patternType="gray125"/></fill>
  <fill><patternFill patternType="solid"><fgColor rgb="FF1D3249"/></patternFill></fill>
  <fill><patternFill patternType="solid"><fgColor rgb="FF47677E"/></patternFill></fill>
 </fills>
 <borders count="1"><border/></borders>
 <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
 <cellXfs count="4">
  <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
  <xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>
  <xf numFmtId="0" fontId="1" fillId="3" borderId="0" xfId="0" applyFont="1" applyFill="1"/>
  <xf numFmtId="49" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>
 </cellXfs>
 <cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>
</styleSheet>''');

  final cells = StringBuffer();
  for (final (i, field) in _columns.entries.indexed) {
    final column = String.fromCharCode(65 + i);
    cells.write('<c r="${column}1" s="${i < 4 ? 1 : 2}" t="inlineStr">'
        '<is><t>${arabic ? field.value : field.key}</t></is></c>');
  }
  part('xl/worksheets/sheet1.xml', '''
<worksheet xmlns="$main">
 <sheetViews><sheetView workbookViewId="0" rightToLeft="${arabic ? 1 : 0}">
  <pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>
 </sheetView></sheetViews>
 <cols>
  <col min="1" max="1" width="26" customWidth="1"/>
  <col min="2" max="2" width="22" style="3" customWidth="1"/>
  <col min="3" max="3" width="46" customWidth="1"/>
  <col min="4" max="4" width="32" customWidth="1"/>
  <col min="5" max="6" width="16" customWidth="1"/>
  <col min="7" max="7" width="32" customWidth="1"/>
  <col min="8" max="10" width="22" customWidth="1"/>
 </cols>
 <sheetData><row r="1" ht="24" customHeight="1">$cells</row></sheetData>
 <dataValidations count="1">
  <dataValidation type="list" allowBlank="1" showErrorMessage="1" sqref="H2:H${bulkExcelMaxOrders + 1}">
   <formula1>"${arabic ? 'عادي,VIP' : 'standard,VIP'}"</formula1>
  </dataValidation>
 </dataValidations>
</worksheet>''');
  return ZipEncoder().encodeBytes(archive);
}
