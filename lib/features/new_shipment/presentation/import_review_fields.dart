import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../data/bulk_excel.dart';
import '../data/import_companies.dart';
import '../domain/checkout_draft.dart';
import 'review_breakdown.dart';
import 'review_style.dart';

/// Bind the existing recipient form directly to the file row. Lazy scrolling,
/// filtering and changing a rate must never discard an edit.
class ImportRecipient extends RecipientDraft {
  ImportRecipient(this.row, this.changed);
  final ExcelOrderDraft row;
  final VoidCallback changed;

  void _write(String key, String value) {
    row.edit({key: value});
    changed();
  }

  @override
  String get name => row['name'];
  @override
  set name(String value) => _write('name', value);
  @override
  String get phone => importedLocalPhone(row['phone']) ?? row['phone'];

  @override
  set phone(String value) => _write('phone', value);
  @override
  String get contents => row['contents'];
  @override
  set contents(String value) => _write('contents', value);
}

class ImportCollection extends StatelessWidget {
  const ImportCollection(this.loc, this.row, this.rate,
      {required this.enabled,
      required this.collect,
      required this.onAmount,
      required this.toggle,
      super.key});
  final AppLocaleController loc;
  final ExcelOrderDraft row;
  final ImportRate? rate;
  final bool enabled, collect;
  final ValueChanged<String> onAmount;
  final ValueChanged<bool> toggle;

  @override
  Widget build(BuildContext context) {
    final allowed = rate?.cod ?? true;
    return Column(children: [
      SwitchListTile(
        key: ValueKey('import-cod-${row.row}'),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        tileColor: PortalStyle.mist,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        controlAffinity: ListTileControlAffinity.leading,
        value: collect,
        title: Text(loc.tr('cod'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        subtitle: Text(
            loc.tr(
                allowed ? 'checkout_goods_help' : 'merchant_rate_unavailable'),
            style: const TextStyle(fontSize: 12)),
        onChanged: enabled && (allowed || collect) ? toggle : null,
      ),
      if (collect)
        TextFormField(
          key: ValueKey('import-amount-${row.row}'),
          enabled: enabled,
          initialValue: ImportRate.amount(row),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: loc.tr('checkout_goods'),
            suffixText: 'OMR',
            errorText: !ImportRate.collects(row)
                ? loc.tr('cod_increment')
                : row.problems['cod_omr'],
            errorMaxLines: 3,
          ),
          onChanged: onAmount,
        ),
    ]);
  }
}

class ImportServiceField extends StatelessWidget {
  const ImportServiceField(this.loc, this.row, this.rate, this.choose,
      {super.key});
  final AppLocaleController loc;
  final ExcelOrderDraft row;
  final ImportRate? rate;
  final VoidCallback? choose;

  @override
  Widget build(BuildContext context) {
    final selected = rate;
    final original = [
      if (row['carrier_name'].isNotEmpty) row['carrier_name'],
      if (row['carrier_id'].isNotEmpty) '#${row['carrier_id']}',
      if (row['service'].isNotEmpty) row['service'],
    ].join(' · ');
    final method = selected?.branch == null
        ? loc.tr('home_delivery')
        : '${loc.tr('branch_pickup')} #${selected!.branch}';
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (selected != null) ...[
          Wrap(spacing: 8, runSpacing: 3, children: [
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                color: const Color(0xffedfcfc),
                child: Text(method,
                    style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xff116171),
                        fontWeight: FontWeight.bold))),
            Text('${selected.name} · ${loc.tr('quote_${selected.service}')}',
                style: const TextStyle(fontSize: 13, color: reviewInk)),
          ]),
          Text(
              "${loc.tr('checkout_eta')} · ${selected.hours} ${loc.tr('hours')}",
              style: reviewNote),
        ] else if (original.isNotEmpty)
          Text(
              loc.isArabic
                  ? 'تحقق من الشركة والخدمة المتاحة لهذا الطلب'
                  : 'Check the company and available service for this order',
              style: reviewNote),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
              child: InkWell(
                  key: ValueKey('import-service-${row.row}'),
                  onTap: choose,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: InputDecoration(
                        enabled: choose != null,
                        suffixIcon: const Icon(Icons.unfold_more, size: 16),
                        suffixIconConstraints:
                            const BoxConstraints(minWidth: 36, minHeight: 38),
                        contentPadding:
                            const EdgeInsetsDirectional.only(start: 10)),
                    child: Text(
                        selected == null
                            ? (original.isNotEmpty
                                ? original
                                : loc.isArabic
                                    ? 'اختر شركة التوصيل والخدمة'
                                    : 'Choose delivery company and service')
                            : '$method — ${reviewAmount(selected.baisa)}',
                        style: const TextStyle(fontSize: 13)),
                  ))),
          const SizedBox(width: 6),
          TextButton.icon(
            onPressed: choose,
            style: TextButton.styleFrom(
                foregroundColor: reviewInk,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                minimumSize: const Size(58, 38)),
            icon: const Icon(Icons.edit_outlined, size: 14),
            label: Text(loc.tr('review_edit'),
                style: const TextStyle(fontSize: 13)),
          )
        ]),
      ]),
    );
  }
}

/// This estimate covers the complete file, including filtered and off-screen
/// orders. The server issues the binding quote only after review.
class ImportTotals extends StatelessWidget {
  const ImportTotals(this.loc, this.rates, this.pickup, {super.key});
  final AppLocaleController loc;
  final List<ImportRate> rates;
  final int? pickup;

  @override
  Widget build(BuildContext context) {
    final groups = <int, ({String name, int count, int charge})>{};
    var shipping = 0;
    for (final rate in rates) {
      final group = groups[rate.id];
      groups[rate.id] = (
        name: rate.name,
        count: (group?.count ?? 0) + 1,
        charge: (group?.charge ?? 0) + rate.baisa
      );
      shipping += rate.baisa;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(
          child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.tr('split'), style: reviewTitle),
                    for (final group in groups.values)
                      ReviewCompany(group.name, shipmentCount(loc, group.count),
                          reviewAmount(group.charge)),
                  ]))),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                ReviewLine(
                    "${loc.tr('shipping')} (${shipmentCount(loc, rates.length)})",
                    '${reviewAmount(shipping)} OMR'),
                if (pickup case final fee?) ...[
                  ReviewLine(loc.tr('review_fee'), '${reviewAmount(fee)} OMR'),
                  const Divider(),
                  ReviewLine(
                      loc.tr('total'), '${reviewAmount(shipping + fee)} OMR',
                      total: true),
                ],
              ]))),
    ]);
  }
}
