import 'package:flutter/material.dart';

import '../data/bulk_excel.dart';
import '../data/import_companies.dart';
import 'review_style.dart';

String importRateLabel(ImportRate rate, bool ar) {
  final service = rate.service == 'vip'
      ? 'VIP'
      : ar
          ? 'عادي'
          : 'Standard';
  return [
    service,
    '${(rate.baisa / 1000).toStringAsFixed(3)} OMR',
    ar ? '${rate.hours} ساعة' : '${rate.hours} h',
    if (rate.branch != null)
      ar ? 'فرع #${rate.branch}' : 'Branch #${rate.branch}',
  ].join(' · ');
}

Future<void> chooseImportCompany(
    BuildContext context, ImportCompanies companies, List<ExcelOrderDraft> rows,
    {required bool bulk}) async {
  final ar = rows.first.sheet.arabic;
  String t(String en, String arabic) => ar ? arabic : en;
  final options = companies.options(rows, bulk: bulk);
  final cod = rows.any((r) =>
      r['cod_omr'].isNotEmpty && (!bulk || ImportCompanies.unassigned(r)));
  final picked = await showDialog<ImportRate>(
      context: context,
      builder: (context) => SimpleDialog(
            title: Text([
              t('Delivery company', 'شركة التوصيل'),
              if (!bulk && rows.single['name'].isNotEmpty) rows.single['name'],
            ].join(' · ')),
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
                child: Text(
                    options.isEmpty
                        ? cod
                            ? t('No company can collect cash for these orders with the selected service and branch. Check the amounts and delivery options.',
                                'لا توجد شركة متاحة لتحصيل مبالغ هذه الطلبات للخدمة والفرع المحددين. تحقق من المبالغ وخيارات التوصيل.')
                            : t('No eligible rate. Check the branch and service for these orders.',
                                'لا يوجد سعر متاح. تحقق من الفرع والخدمة لهذه الطلبات.')
                        : bulk
                            ? t('Apply to matching orders without a company. Prices are per order before the pickup fee.',
                                'يطبق على الطلبات المطابقة بلا شركة. السعر لكل طلب قبل رسوم الاستلام.')
                            : t('Price per order before the pickup fee.',
                                'السعر لكل طلب قبل رسوم الاستلام.'),
                    style: reviewNote),
              ),
              for (final entry in options.entries)
                ListTile(
                  title: Text(entry.key.name, style: reviewTitle),
                  subtitle: Text([
                    importRateLabel(entry.key, ar),
                    if (bulk)
                      t(
                          entry.value.length == 1
                              ? 'Apply to 1 order'
                              : 'Apply to ${entry.value.length} orders',
                          'تطبيق على ${entry.value.length} طلب'),
                  ].join('\n')),
                  onTap: () => Navigator.pop(context, entry.key),
                ),
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(t('Cancel', 'إلغاء'))),
            ],
          ));
  if (picked != null) {
    for (final row in options[picked]!) {
      picked.assign(row);
    }
  }
}
