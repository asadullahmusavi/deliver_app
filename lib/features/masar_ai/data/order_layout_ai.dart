import 'dart:convert';

import '../../new_shipment/data/bulk_excel.dart';
import '../../new_shipment/data/merchant_rates.dart';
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
    'pickup_address',
    'pickup_name',
    'pickup_phone',
  };

  // Never copy arbitrary header strings into the prompt. An export may have
  // a customer's name in its first row or actual order data as a column label.
  static final _words = '''
    to for of the at ship shipping delivery deliver destination drop off dropoff
    pickup pick up collected collect collection from origin departure starting start
    sender dispatch dispatched sending shipper warehouse out leave leaving source
    carrier company courier provider transport transporter by partner logistics firm
    fleet company chosen preferred selected handles takes order assigned handling
    what's what is in this box being sent shipped going goes arrive arriving
    product parcel parchel parcels package packages carry carries providing
    chosen selected provider consignment service delivering agent collect collection
    required preferred as it appears on shown label for our report public
    collection collected handover handed hand departure starting starts end ends
    how can we contact reach whom will receive contents holds inside pack packed
    what included contains selling sold bought stuff details value item merchandise
    should will can we do you they get which where does must need it be taken
    address located return required please enter type details field optional
    المرسل من أين اين الاستلام الاستلام من استلام نقطة الانطلاق انطلاق الشحن
    مرسل للاستلام المرسل منه الارسال الإرسال الانطلاق الشاحنة الناقل شركة الشركة شركات
    المسؤول عن طريق بواسطة ما هي هو في من إلى يتم يتم شحن توصيل تسليم الي
    transporteur société expéditeur enlèvement départ origen remitente recogida transportista
    مبدا مبدأ فرستنده شرکت مقصد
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
    if (label.length > 100 ||
        !RegExp(r"^[\p{L}\p{M} ._'?؟():/–—-]+$", unicode: true)
            .hasMatch(label)) {
      return null;
    }
    final tokens = label
        .replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
        .toLowerCase()
        .split(RegExp(r"[ ._?؟():/–—-]+"))
        .where((s) => s.isNotEmpty);
    if (tokens.isEmpty || tokens.length > 12) return null;
    if (tokens.any(_reserved.contains)) return null;
    if (tokens.every(_words.contains)) return tokens.join(' ');
    // For custom headings with unfamiliar qualifiers, share only recognized
    // vocabulary. Keep possible IDs, private notes and totals out entirely.
    final safe = tokens.where(_words.contains).toList();
    if (safe.length < 2 || safe.length * 3 < tokens.length * 2) return null;
    return safe.join(' ');
  }

  static const _reserved = {
    'id',
    'code',
    'sku',
    'ref',
    'reference',
    'tracking',
    'invoice',
    'billing',
    'bill',
    'total',
    'subtotal',
    'payment',
    'price',
    'cost',
    'charge',
    'cod',
    'fee',
    'amount',
    'cash',
    'paid',
    'note',
    'notes',
    'internal',
    'private',
    'email',
    'driver',
    'seller',
    'vendor',
    'merchant',
    'store',
    'supplier',
    'سعر',
    'المبلغ',
    'مبلغ',
    'الفاتورة',
    'التحصيل',
    'الدفع',
    'معرف',
    'رمز',
    'ملاحظات',
    'التاجر',
    'السائق',
    'المندوب',
    'المتجر',
  };

  static final _origin = RegExp(
      r'(^| )(from|pickup|pick up|collect|collection|collected|origin|source|departure|starting|sender|shipper|warehouse|dispatch|المرسل|مرسل|الاستلام|استلام|الانطلاق|للاستلام|expéditeur|enlèvement|départ|origen|remitente|recogida|مبدا|مبدأ|فرستنده)( |$)');
  static final _carrier = RegExp(
      r'(^| )(carrier|company|courier|fleet|provider|transporter|logistics|الناقل|شركة|الشركة|transporteur|transportista|شرکت)( |$)');
  static final _destination = RegExp(
      r'(^| )(destination|recipient|receiver|customer|consignee|drop|dropoff|buyer|المستلم|العميل|الوجهة|destinataire|destinatario|مقصد|گیرنده)( |$)');

  // A suggestion can classify a column. It can never supply its contents,
  // pick a paid rate, swap sender and recipient, or turn an ID into cash.
  static bool _compatible(String hint, String shape, String field) {
    final origin = _origin.hasMatch(hint);
    if (origin != field.startsWith('pickup_') ||
        origin && _destination.hasMatch(hint)) {
      return false;
    }
    if ((shape == 'phone-like') !=
        (field == 'phone' || field == 'pickup_phone')) {
      return false;
    }
    if (shape == 'locality' &&
        !const {
          'address',
          'pickup_address',
          'address2',
          'city',
          'area',
          'governorate'
        }.contains(field)) {
      return false;
    }
    if (hint.isEmpty && (field == 'first_name' || field == 'last_name')) {
      return false;
    }
    return true;
  }

  static bool _phone(String input) => importedLocalPhone(input) != null;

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
    final labels = hints.values.whereType<String>().where((v) => v.isNotEmpty);
    if (labels.length < 2 || first.values.any(_phone)) return false;
    final shapes = hints.entries
        .where((e) => e.value?.isNotEmpty == true)
        .map((e) => _shape(sheet.rows.skip(1), e.key));
    return shapes.contains('phone-like') ||
        (labels.any(_origin.hasMatch) && shapes.contains('locality'));
  }

  Future<OrderSheet> detect(OrderSheet sheet) async {
    final result = await _detect(sheet);
    // Company selection belongs to review. Exclude these source cells even
    // from the editable extras, without shifting any other cell or row.
    final excluded = result.columns.where((c) {
      final field = result.mapping[c];
      return field == 'carrier_name' ||
          field == 'carrier_id' ||
          (field == null && _carrier.hasMatch(_hint(result.label(c)) ?? ''));
    }).toSet();
    if (excluded.isEmpty) return result;
    final filtered = OrderSheet([
      for (final row in result.rows)
        ExcelRow(row.number,
            Map.of(row.cells)..removeWhere((c, _) => excluded.contains(c))),
    ], headerIndex: result.header, arabic: result.arabic);
    filtered.mapping
      ..clear()
      ..addEntries(
          result.mapping.entries.where((e) => !excluded.contains(e.key)));
    return filtered;
  }

  Future<OrderSheet> _detect(OrderSheet sheet) async {
    if (sheet.columns.every(sheet.mapping.containsKey)) return sheet;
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
    final context = source.mapping.entries
        .where((e) =>
            _options.contains(e.value) &&
            RegExp(r'^[A-Z]{1,3}$').hasMatch(e.key))
        .take(14)
        .map((e) => '${e.key}=${e.value}')
        .join(', ');
    final prefix = 'Match delivery file columns for Masar. '
        'From is pickup, to is delivery. Parcel names are contents. '
        'Prioritize recipient phone, mobile, GSM or WhatsApp. Ignore companies. '
        'Never use a sender or courier as a recipient. '
        'Already mapped: $context. '
        'Only return one JSON object like {"B":"phone"}. Allowed fields: '
        '${_options.difference(known).join(", ")}. '
        'Use each field once. Leave uncertain columns out. '
        'Values are [heading clue, anonymized pattern]. Columns: ';
    final clues = <String, List<String>>{};
    final batches = <Map<String, List<String>>>[];
    final batch = <String, List<String>>{};
    for (final col in source.columns) {
      if (source.mapping.containsKey(col) ||
          !RegExp(r'^[A-Z]{1,3}$').hasMatch(col)) {
        continue;
      }
      final hint = _hint(source.label(col));
      if (hint == null || _carrier.hasMatch(hint)) continue;
      final shape = _shape(source.data, col);
      // OrderSheet already accepts a unique phone column with no heading.
      // If it could not choose one, a model must not guess between contacts.
      if (shape == null || (hint.isEmpty && shape == 'phone-like')) continue;
      final clue = [hint, shape];
      if (prefix.length + jsonEncode({...batch, col: clue}).length >
          CloudChat.maxInput) {
        if (batch.isEmpty) continue;
        batches.add(Map.of(batch));
        batch.clear();
        if (batches.length == 4) break;
      }
      batch[col] = clues[col] = clue;
    }
    if (batch.isNotEmpty) batches.add(batch);
    final response = <String, String>{};
    // Cache repeated page layouts and bound requests for wide exports.
    for (final group in batches) {
      final prompt = prefix + jsonEncode(group);
      if (_unavailable ||
          (_requests.length >= 4 && !_requests.containsKey(prompt))) {
        break;
      }
      final answers =
          await _requests.putIfAbsent(prompt, () => _request(prompt));
      for (final entry in answers.entries) {
        if (group.containsKey(entry.key)) {
          response[entry.key] = entry.value;
        }
      }
    }
    final matches = <String, String>{};
    final valid = response.entries;
    for (final entry in valid) {
      final clue = clues[entry.key];
      final field = entry.value;
      if (clue == null ||
          known.contains(field) ||
          valid.where((e) => e.value == field).length != 1) {
        continue;
      }
      if (!_compatible(clue.first, clue.last, field)) continue;
      matches[entry.key] = field;
    }
    if (matches.containsValue('name') &&
        (matches.containsValue('first_name') ||
            matches.containsValue('last_name'))) {
      matches.removeWhere((_, field) =>
          const {'name', 'first_name', 'last_name'}.contains(field));
    }
    final hasRoute = matches.containsValue('pickup_address') &&
        matches.values.any(const {'address', 'city', 'area'}.contains);
    if (matches.isEmpty ||
        trial &&
            (matches.length < 2 ||
                !(matches.containsValue('phone') || hasRoute))) {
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
