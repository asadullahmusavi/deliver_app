import 'dart:typed_data';

import '../../../core/utils/oman_phone.dart';
import '../domain/checkout_input.dart';
import '../domain/oman_place.dart';
import 'cash_checkout.dart';
import 'excel_classifier.dart';
import 'excel_workbook.dart';
import 'map_link.dart';
import 'order_layouts.dart';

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
    this.city,
    this.area,
    this.latitude,
    this.longitude,
    this.codAmount,
    this.carrierId,
    this.branchId,
  });

  final int row;
  final String name, phone, address, contents, service;
  final double? latitude, longitude;
  final String? city, area;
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
  'quantity': ('Item quantity', 'كمية المنتج'),
  'delivery_notes': ('Delivery instructions', 'تعليمات التوصيل'),
  'governorate': ('Governorate', 'المحافظة'),
  'coordinates': ('Map location', 'الموقع على الخريطة'),
  'pickup_address': ('Pickup address', 'عنوان الاستلام'),
  'pickup_phone': ('Pickup phone', 'هاتف الاستلام'),
  'pickup_name': ('Pickup contact', 'اسم المرسل'),
  'latitude': ('Latitude', 'خط العرض'),
  'longitude': ('Longitude', 'خط الطول'),
  'cod_omr': ('Cash to collect (OMR)', 'مبلغ التحصيل بالريال العماني'),
  'service': ('Standard / VIP', 'نوع الخدمة'),
  'carrier_name': ('Delivery company', 'شركة التوصيل'),
  'carrier_id': ('Carrier ID', 'رقم شركة التوصيل'),
  'branch_id': ('Branch ID', 'رقم الفرع'),
};

String excelFieldLabel(String key, bool arabic) {
  final label = excelFields[key]!;
  return arabic ? label.$2 : label.$1;
}

final _contactLabel = RegExp(
    r'^(?:(?:(?:customer|receiver|recipient)?(?:tel(?:ephone)?|mob(?:ile)?|phone|gsm|whatsapp|contact)(?:\.?(?:no|number))?|'
    r'(?:رقم)?(?:ال)?(?:هاتف|جوال|نقال|تواصل|تلفون|واتساب)(?:المستلم|العميل)?|رقمالمستلم)'
    r'\.?(?:[:：#=]|(?=[+(0-9]))|(?:☎|📞|📱)\ufe0f?)',
    caseSensitive: false);
final _pdfSpacing = RegExp(
    r'[\s\u00ad\u061c\u200b-\u200f\u202a-\u202e\u2060\u2066-\u2069\ufeff]');
final _phoneDash = RegExp(r'(\d)[\u2010-\u2015\u2212\ufe63\uff0d-](?=\d)');
final _groupedInteger = RegExp(r'^\d{1,3}(?:[,٬]\d{3}){2,3}$');
final _dottedPhone =
    RegExp(r'^(?:(?:\+|00)?968\.?)?(?:\d{4}\.\d{4}|\d\d(?:\.\d\d){3})$');
final _exactExponent = RegExp(r'^(\d+)\.(\d+)[eE]\+?0?(\d{1,2})$');

/// Normalize only the number for display and checkout. The original text
/// stays on the draft so unreadable or conflicting cells can be corrected.
String? importedLocalPhone(String value) {
  final text = _phoneText(value);
  return text == null ? null : OmanPhone.local(text);
}

String? _phoneText(String value) {
  if (value.length < 8 || value.length > 120) return null;
  var text = CheckoutInput.decimal(value)
      .replaceAllMapped(
          RegExp('[０-９]'), (m) => (m[0]!.codeUnitAt(0) - 0xff10).toString())
      .replaceAll('＋', '+')
      .replaceAll(_pdfSpacing, '')
      .replaceFirst(_contactLabel, '')
      .replaceAll(RegExp(r'[()（）]'), '')
      .replaceAllMapped(_phoneDash, (m) => m[1]!);
  // A text export may retain Excel's integer formatting or exponent. Never
  // round fractional numbers or invent digits hidden by a short exponent.
  final decimal = _exactExponent.firstMatch(text);
  if (decimal != null) {
    final digits = decimal[2]!;
    final places = int.parse(decimal[3]!);
    if (places > digits.length ||
        digits.substring(places).contains(RegExp('[1-9]'))) {
      return null;
    }
    text = decimal[1]! + digits.substring(0, places);
  } else if (_groupedInteger.hasMatch(text)) {
    text = text.replaceAll(RegExp('[,٬]'), '');
  } else if (_dottedPhone.hasMatch(text)) {
    text = text.replaceAll('.', '');
  } else {
    text = text.replaceFirst(RegExp(r'\.0+$'), '');
  }
  return text;
}

bool _isPhone(String value) => importedLocalPhone(value) != null;

// Excel can store a phone as a number, losing the leading +. Match the
// international forms recognized in delivery PDFs for review only. The
// original cell stays editable and checkout still requires an Oman number.
final _internationalPhone = RegExp(r'^(?:(?:\+|00)[1-9]\d{8,14}|96\d{9,10})$');

bool _looksLikePhone(String value, {required bool international}) {
  final text = _phoneText(value);
  if (text == null) return false;
  return const {'2', '7', '9'}.contains(OmanPhone.local(text)?[0]) ||
      (international && _internationalPhone.hasMatch(text));
}

bool _missingContact(String value) =>
    const {'', '-', '—', '–', 'n/a', 'na'}.contains(value.trim().toLowerCase());

// Some exports combine the customer and number in a single contact cell.
// Split only one complete phone alongside a name, never a free-form note.
final _contactName =
    RegExp(r"^[\p{L}\p{M}][\p{L}\p{M} .'’-]{0,63}$", unicode: true);
final _contactPair = RegExp(
    r"^([\p{L}\p{M}][\p{L}\p{M} .'’-]{0,63}?)\s*[,،;/|:\s–—-]\s*((?:[+＋(（٠-٩۰-۹0-9０-９☎📞📱]|tel|phone|mob|gsm|whats|contact|رقم|هاتف|جوال).*)$",
    caseSensitive: false,
    unicode: true,
    dotAll: true);
final _phoneFirst = RegExp(
    r"^(.+?)\s*[,،;/|:\s–—-]\s*([\p{L}\p{M}][\p{L}\p{M} .'’-]{0,63})$",
    unicode: true,
    dotAll: true);
final _otherContact = RegExp(
    r'\b(sender|from|pickup|origin|merchant|seller|company|courier|carrier|driver|shipper|warehouse|store)\b|المرسل|السائق|المندوب|التاجر|الشركة|البائع',
    caseSensitive: false);
final _nonName = RegExp(
    r'\b(id|order|tracking|ref|reference|invoice|cod|amount|phone|mobile|tel|contact|number)\b|رقم|مبلغ|هاتف|فاتورة|تتبع',
    caseSensitive: false);
(String, String)? _personAndPhone(String value) {
  if (value.length < 10 ||
      value.length > 190 ||
      _isPhone(value) ||
      _otherContact.hasMatch(value)) {
    return null;
  }
  for (final reverse in [false, true]) {
    final pair = (reverse ? _phoneFirst : _contactPair).firstMatch(value);
    if (pair == null) continue;
    final name = pair[reverse ? 2 : 1]!.trim();
    final number = pair[reverse ? 1 : 2]!.trim();
    if (_contactName.hasMatch(name) &&
        !_nonName.hasMatch(name) &&
        _isPhone(number)) {
      return (name, number);
    }
  }
  return null;
}

// Some shipping labels include a phone line in the delivery address. Keep
// the whole source field intact and require a phone label on the same line.
List<String> _inlinePhones(String text) {
  if (text.length > 1000 || _otherContact.hasMatch(text)) return const [];
  final parts = text.split(RegExp(r'[\r\n;؛|،]|,(?!\d)')).map((p) => p.trim());
  final phones = <String>[];
  for (final line in parts) {
    if (!_isPhone(line)) continue;
    // An unlabelled second number could be an alternate contact or a reference.
    if (!_contactLabel
        .hasMatch(CheckoutInput.decimal(line).replaceAll(_pdfSpacing, ''))) {
      return const [];
    }
    phones.add(line);
  }
  return phones;
}

class OrderRowProblem extends FormatException {
  const OrderRowProblem(this.row, String message) : super(message);
  final int row;
}

/// Keep source addresses by Excel letter. Duplicate or blank headings must not
/// overwrite each other. No order can be submitted from this intermediary.
class OrderSheet {
  OrderSheet(List<ExcelRow> input, {this.arabic = false, int? headerIndex})
      : rows = headerIndex == null ? normalizeOrderLayout(input) : input {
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
    if (header >= 0) _useContext();
    // Require a single unlabelled contact column. Keep named IDs, charges
    // and pickup contacts out of this inference.
    if (!mapping.containsValue('phone')) {
      final international = _hasDeliveryContext;
      final phones = columns.where((col) {
        if (label(col).isNotEmpty) return false;
        final sample = data
            .map((r) => r.cells[col])
            .whereType<String>()
            .where((s) => !_missingContact(s));
        return sample.isNotEmpty &&
            sample.every((s) =>
                _looksLikePhone(s, international: international) ||
                _personAndPhone(s) != null);
      });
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

  Iterable<ExcelRow> get data => rows.skip(header + 1);
  bool get _hasDeliveryContext =>
      (mapping.containsValue('name') ||
          mapping.containsValue('pickup_address')) &&
      mapping.values.any(const {'address', 'city', 'area'}.contains);
  String label(String column) =>
      header < 0 ? '' : rows[header].cells[column] ?? '';
  String? _predict(String value) => value.isEmpty || value.length > 100
      ? null
      : _predictions.putIfAbsent(value, () => predictExcelField(value));

  // Read roles together. A merchant's company or an invoice reference must
  // never override a more specific carrier heading or become a phone number.
  void _useContext() {
    String heading(String col) =>
        label(col).toLowerCase().replaceAll(RegExp(r'[_\s.#:：-]+'), ' ').trim();
    const generic = {'company', 'company name', 'الشركة', 'شركة', 'اسم الشركة'};
    final explicitCarrier = mapping.keys.any(
        (c) => mapping[c] == 'carrier_name' && !generic.contains(heading(c)));
    for (final col in columns) {
      final title = heading(col);
      if (explicitCarrier && generic.contains(title)) {
        mapping.remove(col);
        continue;
      }
      // Some exports have both "From" (place) and "Sender" (person).
      // Require a separate route and recipient before assigning the contact.
      if (title == 'sender' &&
          mapping.containsValue('pickup_address') &&
          mapping.containsValue('address') &&
          mapping.containsValue('name') &&
          !mapping.containsValue('pickup_name')) {
        final names = data.map((row) => row.cells[col]).whereType<String>();
        if (names.isNotEmpty && names.every(_contactName.hasMatch)) {
          mapping[col] = 'pickup_name';
          continue;
        }
      }
      final from = const {'from', 'من'}.contains(title);
      final to = const {'to', 'إلى', 'الى'}.contains(title);
      // Short PDF headings can also describe a name or customer reference.
      // Only use them as contacts when the column contains actual phones.
      final contact = const {
        'contact',
        'contact details',
        'contact info',
        'contact information',
        'client contact',
        'how to reach recipient',
        'how to reach customer',
        'contact at destination',
        'reach recipient',
        'call recipient',
        'recipient callback',
        'mobile contact',
        'client number',
        'customer no',
        'customer phone no 968',
        'recipient info',
        'recipient no',
        'contact person details',
        'receiver details',
        'recipient details',
        'name and phone',
        'name phone',
        'name mobile',
        'customer name and phone',
        'phone name',
        'mobile name',
        'customer name phone',
        'recipient name phone',
        'receiver name phone',
        'name and mobile',
        'الاسم والهاتف',
        'اسم المستلم ورقم الهاتف',
        'اسم ورقم المستلم',
        'recipient contact',
        'customer contact',
        'receiver contact',
        'customer number',
        'recipient number',
        'receiver number',
        'no of customer',
        'number of customer',
        'التواصل',
        'رقم المستلم',
        'رقم العميل',
        'رقم الزبون'
      }.contains(title.replaceAll(RegExp(r'\s*[/|&+]\s*'), ' '));
      final pickupContact = const {
        'sender contact',
        'contact at origin',
        'pickup contact',
        'رقم المرسل'
      }.contains(title);
      final number = const {'number', 'رقم', 'الرقم'}.contains(title) &&
          !mapping.containsValue('phone') &&
          _hasDeliveryContext;
      final level = const {
        'shipping method',
        'delivery method',
        'speed',
        'delivery speed',
        'priority',
        'طريقة الشحن',
        'طريقة التوصيل'
      }.contains(title);
      if (!from && !to && !number && !contact && !pickupContact && !level) {
        continue;
      }
      final values = data
          .map((r) => r.cells[col])
          .whereType<String>()
          .where((s) => contact || number ? !_missingContact(s) : s.isNotEmpty)
          .toList();
      if (values.isEmpty) continue;
      if (level) {
        // "Delivery method" may instead mean home/branch. Only use actual
        // service labels, never an implied level from a cost or ETA.
        if (values.every((s) => const {'standard', 'vip', 'عادي', 'مميز'}
            .contains(s.trim().toLowerCase()))) {
          mapping[col] = 'service';
        }
      } else if (number) {
        if (values.every((v) => _looksLikePhone(v, international: true))) {
          mapping[col] = 'phone';
        }
      } else if (contact && values.any((v) => _personAndPhone(v) != null)) {
        mapping[col] = 'name';
      } else if (values.every(_isPhone) ||
          (contact &&
              _hasDeliveryContext &&
              values.every((v) => _looksLikePhone(v, international: true)))) {
        mapping[col] = from || pickupContact ? 'pickup_phone' : 'phone';
      }
    }
  }

  int _detectHeader() {
    // Look past a report title and empty lines, but never consume an order
    // containing a phone as a heading. -1 keeps the first row as data.
    for (final (i, row) in rows.take(20).indexed) {
      final cells = row.cells.values;
      if (cells.any(_isPhone)) return -1;
      final keys = cells.map(_predict).whereType<String>().toSet();
      if (cells.length == 1 && i + 1 < rows.length) {
        final next = rows[i + 1].cells.values;
        if (!next.any(_isPhone) &&
            next.map(_predict).whereType<String>().toSet().length >= 2) {
          continue;
        }
      }
      if (keys.length >= 2 || keys.contains('phone')) return i;
      // Even a single-field list (e.g. Names) can be completed in review.
      if (keys.isNotEmpty &&
          i + 1 < rows.length &&
          row.cells.entries.any((e) =>
              _predict(e.value) != null &&
              rows
                  .skip(i + 1)
                  .take(5)
                  .any((r) => r.cells.containsKey(e.key)))) {
        return i;
      }
      // An unfamiliar first line might be an order with an invalid phone.
      // Keep that row for review.
      if (cells.length >= 3) return -1;
    }
    return -1;
  }

  Never _fail(String en, String ar) => throw FormatException(arabic ? ar : en);

  List<ExcelOrderDraft> review() {
    if (data.isEmpty) {
      _fail('No orders below the headings.', 'لا توجد طلبات تحت العناوين.');
    }
    if (data.length > bulkExcelMaxOrders) {
      _fail('Import up to $bulkExcelMaxOrders orders at once.',
          'يمكن استيراد $bulkExcelMaxOrders طلب بحد أقصى في كل مرة.');
    }
    return [for (final row in data) ExcelOrderDraft._(this, row)];
  }

  List<BulkOrder> orders({String defaultContents = ''}) {
    final drafts = review();
    for (final d in drafts) {
      if (d['contents'].isEmpty && defaultContents.trim().isNotEmpty) {
        d.edit({'contents': defaultContents});
      }
    }
    return List.unmodifiable(drafts.map((draft) => draft.requireOrder()));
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

/// One Excel row, including the original values, until the merchant confirms.
/// An incomplete row is editable, but cannot create a checkout order.
class ExcelOrderDraft {
  ExcelOrderDraft._(this.sheet, this.source) {
    readValues();
  }
  final OrderSheet sheet;
  final ExcelRow source;
  int get row => source.number;
  final _fields = <String, String>{};
  final _edits = <String, String>{};
  final _conflicts = <String, List<String>>{};
  final extra = <String, String>{};
  String operator [](String key) => _fields[key] ?? '';
  List<String> choices(String key) => _conflicts[key] ?? const [];
  String _t(String en, String ar) => sheet.arabic ? ar : en;
  static const requiredKeys = ['name', 'phone', 'address', 'contents'];
  static const optionalKeys = [
    'service',
    'cod_omr',
    'branch_id',
    'carrier_id',
    'latitude',
    'longitude'
  ];

  // A house or way number next to a comma is not a GPS position.
  static final _pair = RegExp(r'^-?\d+(?:\.\d+)?\s*[,،]\s*-?\d+(?:\.\d+)?$');
  static bool _mapUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        const {'http', 'https'}.contains(uri.scheme) &&
        const {
          'maps.google.com',
          'google.com',
          'www.google.com',
          'www.google.com.om',
          'maps.google.com.om',
          'maps.apple.com'
        }.contains(uri.host);
  }

  static Place? mapPoint(String value) {
    final text = CheckoutInput.decimal(value.trim());
    if (!_pair.hasMatch(text) && !_mapUrl(text)) return null;
    return Place.parse(text);
  }

  // Keep reference numbers and amounts on the card. Never suggest them as
  // contact details or copy them into other orders through a shortcut.
  static final _privateOrReference = RegExp(
      r'\b(?:id|order|invoice|tracking|reference|ref|sku|amount|price|cost|subtotal|total|cod|fee|payment|cash|balance|paid|sender|origin|pickup|billing|merchant|seller|email)\b|رقم الطلب|فاتور|معرف|تتبع|السعر|المبلغ|الإجمالي|اجمالي|تحصيل|قيمة|رسوم|الدفع|المرسل|البائع|التاجر|البريد',
      caseSensitive: false);
  bool canReuse(String key, String col) {
    final value = extra[col];
    if (value == null ||
        _privateOrReference.hasMatch(sheet.label(col).replaceAll('_', ' '))) {
      return false;
    }
    if (key == 'phone') return _isPhone(value);
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(value) || _isPhone(value)) {
      return false;
    }
    return switch (key) {
      'name' => value.runes.length <= 64 && !RegExp(r'[@:/\d]').hasMatch(value),
      'address' => value.runes.length <= 255,
      'contents' => value.runes.length <= 500,
      _ => false,
    };
  }

  String? shortLink;
  bool checkPin = false;
  String get locationText => _edits.containsKey('address')
      ? this['address']
      : _fields['location_text'] ?? this['address'];
  String? get governorate =>
      _edits.containsKey('address') ? null : _fields['governorate'];

  /// Re-read only after a new heading is recognized. Keep manual corrections.
  void readValues() {
    _fields.clear();
    _conflicts.clear();
    extra.clear();
    final groups = <String, Set<String>>{};
    for (final col in sheet.columns) {
      final value = source.cells[col];
      if (value == null || value.isEmpty) continue;
      final key = sheet.mapping[col];
      if (key == null) {
        extra[col] = value;
        continue;
      }
      if (key == 'phone' && _missingContact(value)) continue;
      if (key == 'name' || key == 'phone') {
        final pair = _personAndPhone(value);
        if (pair != null) {
          (groups['name'] ??= {}).add(pair.$1);
          (groups['phone'] ??= {}).add(pair.$2);
          continue;
        }
        if (key == 'name' &&
            _isPhone(value) &&
            RegExp(r'contact|phone|mobile|رقم', caseSensitive: false)
                .hasMatch(sheet.label(col))) {
          (groups['phone'] ??= {}).add(value);
          continue;
        }
      }
      (groups[key] ??= {}).add(value);
    }
    if (!groups.containsKey('phone')) {
      final embedded = <String>{
        for (final field in [
          'address',
          'address2',
          'delivery_notes',
          'contents'
        ])
          for (final value in groups[field] ?? const <String>{})
            ..._inlinePhones(value),
      };
      if (embedded.isNotEmpty) groups['phone'] = embedded;
    }
    String combine(List<String> keys, String separator) => keys
        .expand((k) => groups[k] ?? const <String>{})
        .toSet()
        .join(separator);
    final split = [
      ...?groups['first_name'],
      ...?groups['last_name'],
    ].join(' ');
    if (split.isNotEmpty) (groups['name'] ??= {}).add(split);
    final separator = _t(', ', '، ');
    _fields['address'] = combine(
        ['area', 'city', 'governorate', 'address', 'address2'], separator);
    // Keep the original cells separate as well as retaining the full address.
    for (final field in ['city', 'area']) {
      final value = groups[field]?.singleOrNull;
      if (value != null && value.runes.length <= 64) _fields[field] = value;
    }
    _fields['contents'] = combine(['contents'], separator);
    for (final key in ['name', 'phone', 'carrier_name', ...optionalKeys]) {
      final all = groups[key];
      if (all == null) continue;
      if (all.length > 1) {
        if (key == 'phone' &&
            all.every(_isPhone) &&
            all.map(importedLocalPhone).toSet().length == 1) {
          _fields[key] = all.first;
        } else {
          _conflicts[key] = all.toList();
        }
      } else {
        _fields[key] = all.single;
      }
    }

    // Only a unique explicit pin can supply coordinates. Keep unresolvable
    // links visible so a merchant can place the pin without losing the link.
    final locations = {
      ...?groups['coordinates'],
      for (final value in groups['address'] ?? const <String>{})
        if (_mapUrl(value) ||
            MapLink.shortUrl(value) != null ||
            _pair.hasMatch(CheckoutInput.decimal(value)))
          value,
    };
    final target = locations.singleOrNull;
    shortLink = target == null ? null : MapLink.shortUrl(target);
    final point = target == null ? null : mapPoint(target)?.point;
    final hasPair =
        groups.containsKey('latitude') || groups.containsKey('longitude');
    checkPin = locations.isNotEmpty && point == null && !hasPair;
    if (point != null && !hasPair) {
      _fields['latitude'] = point.latitude.toString();
      _fields['longitude'] = point.longitude.toString();
    } else if (locations.isNotEmpty) {
      for (final col in source.cells.keys) {
        if (sheet.mapping[col] == 'coordinates') {
          extra[col] = source.cells[col]!;
        }
      }
    }
    if (groups['governorate']?.singleOrNull case final region?) {
      _fields['governorate'] = region;
      _fields['location_text'] =
          combine(['area', 'city', 'address', 'address2'], separator);
    }
    for (final key in [
      'quantity',
      'delivery_notes',
      'pickup_address',
      'pickup_name',
      'pickup_phone'
    ]) {
      final values = groups[key];
      if (values != null) _fields[key] = values.join(separator);
    }
    _fields.addAll(_edits);
  }

  void edit(Map<String, String> changes) {
    for (final entry in changes.entries) {
      final value = entry.value.trim();
      _fields[entry.key] = value;
      _edits[entry.key] = value;
    }
  }

  String get deliveryAddress => [
        this['address'],
        if (this['delivery_notes'].isNotEmpty) this['delivery_notes'],
      ].join(_t(', ', '، '));

  String get description => [
        this['contents'],
        if (this['quantity'].isNotEmpty) '× ${this['quantity']}',
      ].join(' ');

  String get pickupPhone =>
      importedLocalPhone(this['pickup_phone']) ?? this['pickup_phone'];

  Map<String, String> get problems => _validate().$1;

  BulkOrder requireOrder() {
    final (errors, order) = _validate();
    if (order != null) return order;
    final message = errors.values.first;
    throw OrderRowProblem(
        row, _t('Row $row — $message', 'الصف $row — $message'));
  }

  (Map<String, String>, BulkOrder?) _validate() {
    final errors = <String, String>{};
    String digits(String key) => CheckoutInput.decimal(this[key]);
    for (final key in requiredKeys) {
      if (this[key].isEmpty) {
        final title = excelFieldLabel(key, sheet.arabic);
        errors[key] = _t('Add $title', 'أضف $title');
      }
    }
    for (final (key, text, max) in [
      ('name', this['name'], 64),
      ('address', deliveryAddress, 255),
      ('contents', description, 500)
    ]) {
      if (text.runes.length > max) {
        errors[key] =
            _t('Use up to $max characters.', 'الحد الأقصى $max حرفاً.');
      }
    }
    final phone = importedLocalPhone(this['phone']);
    if (this['phone'].isNotEmpty && phone == null) {
      errors['phone'] = _t(
          'Enter an 8-digit Oman phone number, optionally with +968.',
          'أدخل رقم هاتف عمانياً من 8 أرقام مع أو بدون ‎+968.');
    }
    int? id(String key) {
      final text = digits(key);
      if (text.isEmpty) return null;
      if (!RegExp(r'^[1-9]\d{0,14}$').hasMatch(text)) {
        errors[key] =
            _t('Enter a positive whole number.', 'أدخل عدداً صحيحاً موجباً.');
        return null;
      }
      return int.parse(text);
    }

    final carrier = id('carrier_id'), branch = id('branch_id');
    final lat = digits('latitude'), lng = digits('longitude');
    final latitude = double.tryParse(lat), longitude = double.tryParse(lng);
    if (lat.isNotEmpty || lng.isNotEmpty) {
      if (latitude == null ||
          !latitude.isFinite ||
          latitude < 16.3 ||
          latitude > 26.4) {
        errors['latitude'] =
            _t('Check latitude in Oman.', 'تحقق من خط العرض في عُمان.');
      }
      if (longitude == null ||
          !longitude.isFinite ||
          longitude < 51.8 ||
          longitude > 59.9) {
        errors['longitude'] =
            _t('Check longitude in Oman.', 'تحقق من خط الطول في عُمان.');
      }
    }
    final amount = digits('cod_omr')
        .replaceFirst(
            RegExp(r'^(?:OMR|ر\.?ع\.?)\s*|\s*(?:OMR|ر\.?ع\.?)$',
                caseSensitive: false),
            '')
        .trim();
    String? cod;
    if (this['cod_omr'].isNotEmpty &&
        !RegExp(r'^0+(?:\.0{1,3})?$').hasMatch(amount)) {
      cod = CashCheckout.normalizeGoods(amount);
      if (cod == null) {
        errors['cod_omr'] = _t(
            'Enter COD in OMR in steps of 0.010, or leave it blank.',
            'أدخل مبلغ التحصيل بالريال بمضاعفات 0.010 أو اتركه فارغاً.');
      }
    }
    final service = switch (this['service'].toLowerCase()) {
      '' ||
      'standard' ||
      'normal' ||
      'regular' ||
      'عادي' ||
      'عادية' ||
      'قياسي' =>
        'standard',
      'vip' || 'مميز' || 'سريع' || 'سريعة' => 'vip',
      _ => '',
    };
    if (service.isEmpty) {
      errors['service'] = _t('Choose standard or VIP.', 'اختر عادي أو VIP.');
    }
    for (final key in _conflicts.keys) {
      if (!_edits.containsKey(key)) {
        errors[key] = _t('Choose the correct value.', 'اختر القيمة الصحيحة.');
      }
    }
    if (errors.isNotEmpty) return (errors, null);
    return (
      errors,
      BulkOrder(
        row: row,
        name: this['name'],
        phone: CheckoutInput.phone(phone!),
        address: deliveryAddress,
        city: _edits.containsKey('address') ? null : _fields['city'],
        area: _edits.containsKey('address') ? null : _fields['area'],
        contents: description,
        service: service,
        latitude: latitude,
        longitude: longitude,
        codAmount: cod,
        carrierId: carrier,
        branchId: branch,
      )
    );
  }
}
