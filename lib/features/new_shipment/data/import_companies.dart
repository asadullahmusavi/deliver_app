import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/checkout_input.dart';
import 'bulk_excel.dart';

/// These are the carrier's delivery charges. The server adds the pickup
/// fee once and validates all the selected rates again before payment.
class ImportRate {
  const ImportRate(this.id, this.name, this.service, this.branch, this.cod,
      this.baisa, this.hours);

  final int id;
  final String name, service;
  final int? branch;
  final bool cod;
  final int baisa, hours;

  static String amount(
          ExcelOrderDraft row) =>
      CheckoutInput.decimal(row['cod_omr'])
          .replaceFirst(
              RegExp(r'^(?:OMR|ر\.?ع\.?)\s*|\s*(?:OMR|ر\.?ع\.?)$',
                  caseSensitive: false),
              '')
          .trim();
  static bool collects(ExcelOrderDraft row) {
    final value = amount(row);
    return value.isNotEmpty && double.tryParse(value) != 0;
  }

  bool accepts(ExcelOrderDraft row, {required bool keepService}) {
    final branchId = CheckoutInput.decimal(row['branch_id']);
    if (branchId.isEmpty ? branch != null : branchId != '$branch') return false;
    if (!cod && collects(row)) return false;
    final requested = row['service'].toLowerCase();
    if (!keepService || requested.isEmpty) return true;
    return switch (requested) {
      'standard' ||
      'normal' ||
      'regular' ||
      'عادي' ||
      'عادية' ||
      'قياسي' =>
        service == 'standard',
      'vip' || 'مميز' || 'سريع' || 'سريعة' => service == 'vip',
      _ => false,
    };
  }

  void assign(ExcelOrderDraft row) {
    row.edit({
      'carrier_id': '$id',
      'carrier_name': name,
      'service': service,
    });
  }
}

class ImportCompanies {
  ImportCompanies(this.rates,
      {this.pickupBaisa, this.pointsPerShipment, Map<int, String>? names})
      : _names = names ?? {for (final r in rates) r.id: r.name};
  final Map<int, String> _names;
  final int? pickupBaisa, pointsPerShipment;
  final List<ImportRate> rates;

  static Future<ImportCompanies> load(ApiClient api) async {
    final data = await api.getJson(ApiEndpoints.carriers);
    final carriers = data['carriers'];
    if (carriers is! List) throw const FormatException();
    final rates = <ImportRate>[];
    final names = <int, String>{};
    for (final c in carriers) {
      if (c is! Map || c['name'] is! String || c['rates'] is! List) continue;
      final id = int.tryParse('${c['id']}');
      final name = (c['name'] as String).trim();
      if (id == null || id <= 0 || name.isEmpty) continue;
      names[id] = name;
      for (final r in c['rates'] as List) {
        if (r is! Map || !const {'standard', 'vip'}.contains(r['service'])) {
          continue;
        }
        final price = int.tryParse('${r['price_baisa']}');
        final hours = int.tryParse('${r['eta_hours']}');
        final branch = int.tryParse('${r['branch_id']}');
        if (price == null ||
            price < 0 ||
            price % 10 != 0 ||
            hours == null ||
            hours < 1 ||
            (r['branch_id'] != null && (branch == null || branch < 1))) {
          continue;
        }
        rates.add(ImportRate(id, name, r['service'] as String, branch,
            r['cod'] == true, price, hours));
      }
    }
    rates.sort((a, b) => a.baisa.compareTo(b.baisa));
    int? nonNegative(String key) {
      final value = int.tryParse('${data[key]}');
      return value != null && value >= 0 ? value : null;
    }

    return ImportCompanies(rates,
        names: names,
        pickupBaisa: nonNegative('pickup_fee_baisa'),
        pointsPerShipment: nonNegative('points_per_shipment'));
  }

  /// A blank company may be filled in bulk. Never overwrite a company
  /// supplied by the merchant, including an ambiguous or unavailable name.
  static bool unassigned(ExcelOrderDraft row) =>
      row['carrier_id'].isEmpty &&
      row['carrier_name'].isEmpty &&
      row.choices('carrier_id').isEmpty &&
      row.choices('carrier_name').isEmpty;

  // Compare display names locally. Never use a guessed spelling, a partial
  // name or the cheapest rate to decide which company the merchant meant.
  static String _nameKey(String text) => text
      .toLowerCase()
      .replaceAll(
          RegExp(
              r'[\u0640\u064b-\u065f\u061c\u200b-\u200f\u202a-\u202e\u2066-\u2069\ufeff]'),
          '')
      .replaceAll(RegExp(r'[\s._–—‑-]+'), '');

  // Printed manifests often shorten a directory name such as
  // "Dalli Delivery LLC" to "Dalli". Strip only complete business suffixes.
  static String _brand(String name) {
    final base = name
        .toLowerCase()
        .trim()
        .replaceFirst(RegExp(r'^شركة\s+'), '')
        .replaceFirst(
            RegExp(
                r'(?:[\s,]+(?:l\.?l\.?c\.?|s\.?p\.?c\.?|company|co\.?|delivery|logistics|shipping|express|services|courier|للتوصيل|للشحن|للنقل|للتوصيل السريع))+$'),
            '');
    final key = _nameKey(base);
    return key.length >= 4 && RegExp(r'\p{L}', unicode: true).hasMatch(key)
        ? key
        : '';
  }

  int? _resolveName(String input) {
    final exact = _names.entries.where((e) => input == e.value.toLowerCase());
    if (exact.isNotEmpty) return exact.singleOrNull?.key;
    final key = _nameKey(input);
    if (key.isEmpty) return null;
    final normalized = _names.entries.where((e) => _nameKey(e.value) == key);
    if (normalized.isNotEmpty) return normalized.singleOrNull?.key;
    // Only expand a short name. Do not silently replace a named business
    // such as "A Delivery" with a different "A Express".
    if (_brand(input) != key) return null;
    return _names.entries
        .where((e) => _brand(e.value) == key)
        .singleOrNull
        ?.key;
  }

  // A missing or nonstandard title can still be resolved against the live
  // directory. Only use one consistent column. Never infer a numeric ID,
  // mutate an explicit choice, or send names to a chat model.
  String? carrierColumn(OrderSheet sheet) {
    if (sheet.mapping.containsValue('carrier_name') ||
        sheet.mapping.containsValue('carrier_id')) {
      return null;
    }
    final fields = sheet.mapping.values;
    if (!fields
            .any(const {'address', 'area', 'city', 'coordinates'}.contains) ||
        !fields.any(
            const {'name', 'phone', 'contents', 'pickup_address'}.contains)) {
      return null;
    }
    final candidates = sheet.columns.where((column) {
      if (sheet.mapping.containsKey(column)) return false;
      final title = sheet
          .label(column)
          .toLowerCase()
          .trim()
          .replaceAll(RegExp(r'[\s._/-]+'), ' ');
      if (title.length > 80 || _excludedHeading.hasMatch(title)) return false;
      final values = sheet.data
          .map((r) => r.cells[column])
          .whereType<String>()
          .where((s) => s.trim().isNotEmpty)
          .toSet();
      if (values.isEmpty || values.length > 200) return false;
      final companies = <int>{};
      for (final value in values) {
        if (value.length > 120) return false;
        final id = _resolveName(value.trim().toLowerCase());
        if (id == null) return false;
        companies.add(id);
      }
      return title.isEmpty ||
          _shippingHeading.hasMatch(title) ||
          companies.length >= 2;
    });
    return candidates.singleOrNull;
  }

  static final _excludedHeading = RegExp(
      r'\b(id|order|recipient|sender|seller|customer|buyer|merchant|store|pickup|driver|product|notes?|billing|account|reference|tracking|sku|fee|price|amount|payment|invoice|cod|phone|mobile|address|cost)\b|المرسل|المستلم|العميل|الزبون|السائق|المتجر|التاجر|رقم|سعر|مبلغ|معرف|هاتف|عنوان');
  static final _shippingHeading = RegExp(
      r'\b(shipp?ing|delivery|deliver|logistics|carrier|co|courier|company|partner|provider|shipper|fleet|transport)\b|شرك|شحن|توصيل|ناقل');

  ImportRate? match(ExcelOrderDraft row) {
    final id = CheckoutInput.decimal(row['carrier_id']);
    final name = row['carrier_name'].trim().toLowerCase();
    if (id.isEmpty && name.isEmpty) return null;
    // Resolve the business against the full directory before applying rate
    // filters. An unavailable carrier must not resolve to a different one.
    final company = id.isEmpty ? _resolveName(name) : int.tryParse(id);
    if (company == null || !_names.containsKey(company)) return null;
    if (id.isNotEmpty &&
        name.isNotEmpty &&
        _nameKey(_names[company]!) != _nameKey(name) &&
        _resolveName(name) != company) {
      return null;
    }
    return rates
        .where((r) =>
            r.id == company &&
            (row['service'].isNotEmpty || r.service == 'standard') &&
            r.accepts(row, keepService: true))
        .singleOrNull;
  }

  /// One choice can cover many rows with different delivery destinations.
  /// Keep explicit service levels and require matching branches and COD.
  Map<ImportRate, List<ExcelOrderDraft>> options(List<ExcelOrderDraft> rows,
      {required bool bulk}) {
    final targets = bulk ? rows.where(unassigned).toList() : rows;
    return {
      for (final rate in rates)
        if (targets.where((r) => rate.accepts(r, keepService: bulk)).toList()
            case final matches when matches.isNotEmpty)
          rate: matches,
    };
  }
}
