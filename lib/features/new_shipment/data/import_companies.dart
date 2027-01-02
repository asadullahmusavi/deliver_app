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
  ImportCompanies(this.rates, {this.pickupBaisa, this.pointsPerShipment});
  final int? pickupBaisa, pointsPerShipment;
  final List<ImportRate> rates;

  static Future<ImportCompanies> load(ApiClient api) async {
    final data = await api.getJson(ApiEndpoints.carriers);
    final carriers = data['carriers'];
    if (carriers is! List) throw const FormatException();
    final rates = <ImportRate>[];
    for (final c in carriers) {
      if (c is! Map || c['name'] is! String || c['rates'] is! List) continue;
      final id = int.tryParse('${c['id']}');
      final name = (c['name'] as String).trim();
      if (id == null || id <= 0 || name.isEmpty) continue;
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
      .replaceAll(RegExp(r'[\u0640\u064b-\u065f\u200c-\u200f]'), '')
      .replaceAll(RegExp(r'[\s._–-]+'), '');

  ImportRate? match(ExcelOrderDraft row) {
    final id = CheckoutInput.decimal(row['carrier_id']);
    final name = row['carrier_name'].trim().toLowerCase();
    if (id.isEmpty && name.isEmpty) return null;
    var candidates = rates.where((r) => id.isEmpty || id == r.id.toString());
    if (name.isNotEmpty) {
      final exact = candidates.where((r) => name == r.name.toLowerCase());
      final key = _nameKey(name);
      candidates = exact.isNotEmpty || key.isEmpty
          ? exact
          : candidates.where((r) => _nameKey(r.name) == key);
    }
    // Check identity before filtering by branch, COD and service. The only
    // eligible standard rate could still belong to the wrong business.
    if (candidates.map((r) => r.id).toSet().length != 1) return null;
    return candidates
        .where((r) =>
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
