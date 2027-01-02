import 'dart:convert';

import '../../new_shipment/data/bulk_excel.dart';
import '../../new_shipment/data/merchant_rates.dart';
import '../../new_shipment/domain/checkout_input.dart';
import 'cloud_chat.dart';

/// One instance per attachment. The model sees layout clues, never the
/// workbook, file name, chat history or examples of actual order values.
/// Only the original cells can supply data to an editable draft.
class OrderLayoutAI {
  OrderLayoutAI(this._api);
  final ChatApi _api;
  final _requests = <String, Future<Map<String, String>>>{};
  bool _unavailable = false, _applied = false;
  bool get unavailable => _unavailable;
  bool get applied => _applied;

  static const _options = {
    'name',
    'first_name',
    'last_name',
    'phone',
    'address',
    'address2',
    'city',
    'area',
    'governorate',
    'contents',
  };

  // Never copy arbitrary header strings into the prompt. An export may have
  // a customer's name in its first row or actual order data as a column label.
  static final _words = '''
    to for of the at ship shipping delivery deliver destination drop off dropoff
    how where send receiving consignee recipient receiver client consumer customer buyer
    purchaser addressee party person contact full given family first last surname
    name title dear beneficiary individual who gets parcel package shipment
    landline tel telephone mobile cellphone cell phone gsm number no whatsapp
    reach call callback dial primary contactable on via messaging wa msg
    location place address area locality neighborhood district town street road
    house villa building flat unit block directions nearest landmark zone city
    village wilayat governorate state province region details line resides lives
    goods what inside item items ordered merchandise products product description
    contents contains cargo packed packing box bag purchased article articles
    اسم الاسم العميل الزبون الشخص المستفيد المشتري المستلم مستقبل المستلمين
    صاحب الطلب للشحنة لمن الشحنة شحنة إلى اليه إليه عنوان العنوان المقصد
    وجهة الوجهة التسليم للتسليم التوصيل للتوصيل موقع الموقع سكن السكن المنزل بيت
    المنطقة مكان المكان تفاصيل بالتفصيل الحي القرية الشارع ولاية الولاية المحافظة
    مدينة المدينة البلدة محافظة رقم تواصل التواصل اتصال الاتصال للتواصل للاتصال
    الهاتف هاتف النقال رقم الجوال موبايل الموبايل واتس اب واتساب الواتساب
    الطلبية بضاعة البضاعة القطعة المنتج المنتجات محتوى محتويات الصندوق الطرد
    نام خریدار مشتری گیرنده شماره تلفن تماس موبایل نشانی آدرس محل شهر منطقه کالا
    prénom nom du de destinataire adresse livraison téléphone portable ville
    quartier contenu article produit nombre del destinatario teléfono dirección
    entrega ciudad pedido contenido producto alıcı adı soyadı telefon adres ilçe
    ürün ग्राहक का नाम फ़ोन फोन नंबर मोबाइल पता शहर सामान
    收件人 姓名 电话 手机号码 地址 城市 商品 品名
  '''
      .trim()
      .split(RegExp(r'\s+'))
      .toSet();

  static String? _hint(String label) {
    if (label.isEmpty) return '';
    if (label.length > 60 ||
        !RegExp(r'^[\p{L}\p{M} ._-]+$', unicode: true).hasMatch(label)) {
      return null;
    }
    final tokens =
        label.toLowerCase().split(RegExp('[ ._-]+')).where((s) => s.isNotEmpty);
    if (tokens.isEmpty || tokens.length > 6 || !tokens.every(_words.contains)) {
      return null;
    }
    return tokens.join(' ');
  }

  static bool _phone(String input) => CheckoutInput.validPhone(input
      .replaceAll(RegExp(r'[()\u200e\u200f]'), '')
      .replaceAllMapped(RegExp(r'(\d)-(?=\d)'), (m) => m[1]!));

  static String? _shape(Iterable<ExcelRow> rows, String column) {
    final cells = rows
        .map((r) => r.cells[column])
        .whereType<String>()
        .where((v) => v.isNotEmpty)
        .take(16)
        .toList();
    if (cells.isEmpty) return null;
    if (cells.where(_phone).length * 4 >= cells.length * 3) return 'phone-like';
    if (cells.any(
            (s) => s.length > 512 || s.contains('@') || s.contains('://')) ||
        !cells.any((s) => RegExp(r'\p{L}', unicode: true).hasMatch(s))) {
      return null;
    }
    if (cells.take(4).every((s) => importAddressPoint(s) != null)) {
      return 'locality';
    }
    final words = cells.fold<int>(
        0, (total, s) => total + s.split(RegExp(r'\s+')).length);
    final length = words > cells.length * 4
        ? 'long'
        : words > cells.length
            ? 'few words'
            : 'one word';
    return cells.toSet().length * 2 < cells.length
        ? 'repeated $length'
        : length;
  }

  // Some multilingual headings have no match in the local classifier.
  // Require evidence in the data below them. A model cannot drop row one.
  static bool _possibleHeader(OrderSheet sheet) {
    if (sheet.header >= 0 || sheet.rows.length < 2) return false;
    final first = sheet.rows.first.cells;
    final hints = first.map((key, value) => MapEntry(key, _hint(value)));
    return first.length >= 2 &&
        !first.values.any(_phone) &&
        hints.values.whereType<String>().where((v) => v.isNotEmpty).length >=
            2 &&
        hints.entries.any((entry) =>
            entry.value != null &&
            entry.value!.isNotEmpty &&
            _shape(sheet.rows.skip(1), entry.key) == 'phone-like');
  }

  Future<OrderSheet> detect(OrderSheet sheet) async {
    if (!_api.configured || _unavailable) {
      _unavailable = true;
      return sheet;
    }
    final trial = _possibleHeader(sheet);
    final source = trial
        ? OrderSheet(sheet.rows, headerIndex: 0, arabic: sheet.arabic)
        : sheet;
    final known = source.mapping.values.where(_options.contains).toSet();
    // A full name and split name parts would create conflicting recipients.
    if (known.contains('name')) known.addAll(['first_name', 'last_name']);
    if (known.contains('first_name') || known.contains('last_name')) {
      known.add('name');
    }
    final prefix = 'Match delivery file columns to recipient fields for Masar. '
        'Only return one JSON object like {"B":"phone"}. Allowed fields: '
        '${_options.difference(known).join(", ")}. '
        'Use each field once. Leave uncertain columns out. '
        'Values are [heading clue, anonymized pattern]. Columns: ';
    final clues = <String, List<String>>{};
    for (final col in source.columns) {
      if (source.mapping.containsKey(col) ||
          !RegExp(r'^[A-Z]{1,3}$').hasMatch(col)) {
        continue;
      }
      final hint = _hint(source.label(col));
      if (hint == null) continue;
      final shape = _shape(source.data, col);
      if (shape == null) continue;
      clues[col] = [hint, shape];
      if (prefix.length + jsonEncode(clues).length > CloudChat.maxInput) {
        clues.remove(col);
        break;
      }
    }
    if (clues.isEmpty) return sheet;
    final prompt = prefix + jsonEncode(clues);
    // A 200-row invoice export should not make 200 chat requests, even
    // when separate pages have different samples or malformed headings.
    if (_requests.length >= 4 && !_requests.containsKey(prompt)) return sheet;
    final response =
        await _requests.putIfAbsent(prompt, () => _request(prompt));
    final matches = <String, String>{};
    final valid = response.entries.where((e) => clues.containsKey(e.key));
    for (final entry in valid) {
      final clue = clues[entry.key];
      final field = entry.value;
      if (clue == null ||
          known.contains(field) ||
          valid.where((e) => e.value == field).length != 1) {
        continue;
      }
      final shape = clue.last;
      if ((field == 'phone') != (shape == 'phone-like')) continue;
      if (shape == 'locality' &&
          !const {'address', 'address2', 'city', 'area', 'governorate'}
              .contains(field)) {
        continue;
      }
      if (clue.first.isEmpty &&
          (field == 'first_name' || field == 'last_name')) {
        continue;
      }
      matches[entry.key] = field;
    }
    if (matches.containsValue('name') &&
        (matches.containsValue('first_name') ||
            matches.containsValue('last_name'))) {
      matches.removeWhere((_, field) =>
          const {'name', 'first_name', 'last_name'}.contains(field));
    }
    if (matches.isEmpty ||
        trial && (matches.length < 2 || !matches.containsValue('phone'))) {
      return sheet;
    }
    source.mapping.addAll(matches);
    _applied = true;
    return source;
  }

  Future<Map<String, String>> _request(String prompt) async {
    try {
      final raw = await _api
          .reply(prompt, const [], arabic: false)
          .timeout(const Duration(seconds: 12));
      if (raw.length > 2000) throw const FormatException();
      final body = raw
          .trim()
          .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), '');
      final data = jsonDecode(body);
      if (data is Map<String, dynamic>) {
        return {
          for (final e in data.entries)
            if (e.value is String && _options.contains(e.value))
              e.key: e.value as String
        };
      }
    } on Exception {
      // Local matching and manual editing remain available.
    }
    _unavailable = true;
    return {};
  }
}
