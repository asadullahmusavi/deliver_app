import 'dart:typed_data';

import '../domain/checkout_input.dart';
import 'cash_checkout.dart';
import 'excel_classifier.dart';
import 'excel_workbook.dart';

export 'excel_workbook.dart' show ExcelWorkbook, ExcelRow, bulkExcelMaxBytes;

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

const excelFields = <String, (String, String)>{
  'name': ('Recipient name', 'اسم المستلم'),
  'first_name': ('First name', 'الاسم الأول'),
  'last_name': ('Last name', 'اسم العائلة'),
  'phone': ('Phone', 'رقم الهاتف'),
  'address': ('Delivery address', 'عنوان التوصيل'),
  'address2': ('Address line 2', 'تكملة العنوان'),
  'area': ('Area', 'المنطقة'),
  'city': ('City / wilayat', 'المدينة أو الولاية'),
  'contents': ('Parcel contents', 'محتويات الشحنة'),
  'latitude': ('Latitude', 'خط العرض'),
  'longitude': ('Longitude', 'خط الطول'),
  'cod_omr': ('Cash to collect (OMR)', 'مبلغ التحصيل بالريال العماني'),
  'service': ('Standard / VIP', 'نوع الخدمة'),
  'carrier_id': ('Carrier ID', 'رقم شركة التوصيل'),
  'branch_id': ('Branch ID', 'رقم الفرع'),
};

String excelFieldLabel(String key, bool arabic) {
  final label = excelFields[key]!;
  return arabic ? label.$2 : label.$1;
}

String _cleanPhone(String value) => CheckoutInput.decimal(value)
    .replaceAll(RegExp(r'[()\u200e\u200f]'), '')
    .replaceAllMapped(RegExp(r'(\d)-(?=\d)'), (match) => match[1]!);

bool _isPhone(String value) => CheckoutInput.validPhone(_cleanPhone(value));

class OrderRowProblem extends FormatException {
  const OrderRowProblem(this.row, String message) : super(message);
  final int row;
}

/// Keep source addresses by Excel letter. Duplicate or blank headings must not
/// overwrite each other. No order can be submitted from this intermediary.
class OrderSheet {
  OrderSheet(this.rows, {this.arabic = false, int? headerIndex}) {
    if (rows.isEmpty) {
      _fail('This sheet is empty.', 'هذه الورقة فارغة.');
    }
    header = headerIndex ?? _detectHeader();
    if (header < -1 || header >= rows.length) throw const FormatException();
    final letters = <String>{};
    for (final row in rows.skip(header < 0 ? 0 : header)) {
      letters.addAll(row.cells.keys);
    }
    columns = letters.toList()
      ..sort((a, b) =>
          a.length == b.length ? a.compareTo(b) : a.length.compareTo(b.length));
    if (columns.length > 128) {
      _fail('Use up to 128 columns.', 'استخدم ١٢٨ عموداً بحد أقصى.');
    }
    for (final col in columns) {
      final key = _predict(label(col));
      if (key != null) mapping[col] = key;
    }
    // For an unlabelled column only, recognize an unambiguous Oman phone
    // pattern. Never infer payment amounts, IDs or coordinates from numbers.
    if (!mapping.containsValue('phone')) {
      final phones = columns.where((col) =>
          label(col).isEmpty &&
          data.isNotEmpty &&
          data.take(12).every((r) => _isPhone(r.cells[col] ?? '')));
      final phone = phones.singleOrNull;
      if (phone != null) mapping[phone] = 'phone';
    }
  }

  final List<ExcelRow> rows;
  final bool arabic;
  late final int header;
  late final List<String> columns;
  final mapping = <String, String>{};
  final _predictions = <String, String?>{};
  final _edits = <int, Map<String, String>>{};

  Iterable<ExcelRow> get data => rows.skip(header + 1);
  String label(String column) =>
      header < 0 ? '' : rows[header].cells[column] ?? '';
  String? _predict(String value) => value.isEmpty || value.length > 100
      ? null
      : _predictions.putIfAbsent(value, () => predictExcelField(value));

  int _detectHeader() {
    // Look past a report title and empty lines, but never consume an order
    // containing a phone as a heading. -1 keeps the first row as data.
    for (final (i, row) in rows.take(20).indexed) {
      final cells = row.cells.values;
      if (cells.any(_isPhone)) return -1;
      if (cells.length < 2) continue;
      final keys = cells.map(_predict).whereType<String>().toSet();
      if (keys.length >= 2 || keys.contains('phone')) return i;
      // An unfamiliar first line might be an order with an invalid phone.
      // Retain it until the merchant explicitly chooses a heading row.
      if (cells.length >= 3) return -1;
    }
    return -1;
  }

  String sample(String col) {
    for (final row in data) {
      final text = value(row, col);
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  String value(ExcelRow row, String col) =>
      _edits[row.number]?[col] ?? row.cells[col] ?? '';

  void correct(int rowNumber, Map<String, String> changes) {
    _edits[rowNumber] = {
      ...?_edits[rowNumber],
      for (final entry in changes.entries) entry.key: entry.value.trim()
    };
  }

  Never _fail(String en, String ar) => throw FormatException(arabic ? ar : en);

  List<BulkOrder> orders({String defaultContents = ''}) {
    if (data.isEmpty) {
      _fail('No orders below the headings.', 'لا توجد طلبات تحت العناوين.');
    }
    if (data.length > bulkExcelMaxOrders) {
      _fail('Import up to $bulkExcelMaxOrders orders at once.',
          'يمكن استيراد $bulkExcelMaxOrders طلب بحد أقصى في كل مرة.');
    }
    final selected = <String>{};
    for (final entry in mapping.entries) {
      final field = entry.value;
      if (!excelFields.containsKey(field) || !columns.contains(entry.key)) {
        _fail('Check the selected columns.', 'تحقق من اختيار الأعمدة.');
      }
      if (!selected.add(field)) {
        final title = excelFieldLabel(field, arabic);
        _fail('Choose one column for $title. Ignore any duplicates.',
            'اختر عموداً واحداً لحقل «$title» وتجاهل الأعمدة المكررة.');
      }
    }
    if (selected.contains('name') &&
        (selected.contains('first_name') || selected.contains('last_name'))) {
      _fail('Use the full name or the separate name columns.',
          'استخدم الاسم الكامل أو أعمدة الاسم المنفصلة.');
    }
    if (!selected.contains('phone') ||
        selected.intersection({'name', 'first_name'}).isEmpty ||
        selected
            .intersection({'address', 'address2', 'area', 'city'}).isEmpty) {
      _fail('Match a recipient name, phone and delivery address.',
          'حدد أعمدة اسم المستلم ورقم الهاتف وعنوان التوصيل.');
    }
    if (!selected.contains('contents') && defaultContents.trim().isEmpty) {
      _fail('Match a contents column or enter a shared description.',
          'حدد عمود المحتويات أو أدخل وصفاً مشتركاً للشحنات.');
    }
    if (selected.contains('latitude') != selected.contains('longitude')) {
      _fail('Match both latitude and longitude, or ignore both.',
          'حدد خطي العرض والطول معاً أو تجاهلهما معاً.');
    }

    final result = <BulkOrder>[];
    for (final row in data) {
      final fields = <String, String>{};
      for (final entry in mapping.entries) {
        final text = value(row, entry.key);
        if (text.isNotEmpty) fields[entry.value] = text;
      }
      fields['name'] ??= [fields['first_name'], fields['last_name']]
          .whereType<String>()
          .join(' ');
      fields['address'] = [
        fields['area'],
        fields['city'],
        fields['address'],
        fields['address2']
      ].whereType<String>().toSet().join(arabic ? '، ' : ', ');
      fields['contents'] ??= defaultContents.trim();
      result.add(_order(row.number, fields));
    }
    return List.unmodifiable(result);
  }

  BulkOrder _order(int number, Map<String, String> fields) {
    Never invalid(String en, String ar) => throw OrderRowProblem(
        number, arabic ? 'الصف $number — $ar' : 'Row $number — $en');

    String requiredText(String key, int max) {
      final value = fields[key] ?? '';
      if (value.isEmpty || value.runes.length > max) {
        invalid('Enter $key (1–$max characters).',
            'أدخل ${excelFieldLabel(key, true)} (من 1 إلى $max حرفاً).');
      }
      return value;
    }

    String digits(String key) => CheckoutInput.decimal(fields[key] ?? '');
    int? id(String key) {
      final text = digits(key);
      if (text.isEmpty) return null;
      if (!RegExp(r'^[1-9]\d{0,14}$').hasMatch(text)) {
        invalid('Enter a positive whole number for $key.',
            'أدخل عدداً صحيحاً موجباً في ${excelFieldLabel(key, true)}.');
      }
      return int.parse(text);
    }

    final phone = _cleanPhone(fields['phone'] ?? '');
    if (!CheckoutInput.validPhone(phone)) {
      invalid('Enter an 8-digit Oman phone number, optionally with +968.',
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
      invalid('Enter both coordinates in Oman or leave both blank.',
          'أدخل الإحداثيين داخل سلطنة عمان أو اتركهما فارغين.');
    }
    final amount = digits('cod_omr')
        .replaceFirst(
            RegExp(r'^(?:OMR|ر\.?ع\.?)\s*|\s*(?:OMR|ر\.?ع\.?)$',
                caseSensitive: false),
            '')
        .trim();
    String? cod;
    if (fields.containsKey('cod_omr') && amount.isEmpty) {
      invalid(
          'Enter a COD amount in OMR.', 'أدخل مبلغ التحصيل بالريال العماني.');
    }
    if (amount.isNotEmpty && !RegExp(r'^0+(?:\.0{1,3})?$').hasMatch(amount)) {
      cod = CashCheckout.normalizeGoods(amount);
      if (cod == null) {
        invalid('Enter COD in OMR in steps of 0.010, or leave it blank.',
            'أدخل مبلغ التحصيل بالريال بمضاعفات 0.010 أو اتركه فارغاً.');
      }
    }
    final service = switch (fields['service']?.toLowerCase()) {
      null ||
      'standard' ||
      'normal' ||
      'regular' ||
      'عادي' ||
      'عادية' ||
      'قياسي' =>
        'standard',
      'vip' || 'مميز' || 'سريع' || 'سريعة' => 'vip',
      _ => invalid('Choose standard or VIP.', 'اختر عادي أو VIP.'),
    };
    return BulkOrder(
      row: number,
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

List<BulkOrder> parseBulkExcel(Uint8List bytes, {bool arabic = false}) {
  final book = ExcelWorkbook.open(bytes, arabic: arabic);
  if (book.sheetNames.length != 1) {
    throw FormatException(
        arabic ? 'اختر ورقة الطلبات.' : 'Choose an orders sheet.');
  }
  return OrderSheet(book.read(0), arabic: arabic).orders();
}
