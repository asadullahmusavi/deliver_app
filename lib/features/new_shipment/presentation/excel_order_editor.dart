import 'package:flutter/material.dart';

import '../data/bulk_excel.dart';
import '../data/excel_review.dart';
import 'review_style.dart';

/// The normal completion action asks for just the missing or invalid fields.
/// The pencil also lets the merchant change any prefilled order detail.
Future<void> editExcelOrder(
    BuildContext context, ExcelReview review, ExcelOrderDraft row, int index,
    {bool all = false, bool requireAmount = false}) async {
  final ar = review.sheet.arabic;
  String t(String en, String arabic) => ar ? arabic : en;
  final problems = row.problems;
  final keys = <String>{
    ...problems.keys,
    if (requireAmount) 'cod_omr',
    if (all) ...ExcelOrderDraft.requiredKeys,
    if (all) ...ExcelOrderDraft.optionalKeys,
    for (final key in ['quantity', 'delivery_notes'])
      if (row[key].isNotEmpty &&
          (all ||
              (key == 'quantity' &&
                  row['contents'].isNotEmpty &&
                  problems.containsKey('contents')) ||
              (key == 'delivery_notes' &&
                  row['address'].isNotEmpty &&
                  problems.containsKey('address'))))
        key,
  };
  final inputs = {
    for (final key in keys) key: TextEditingController(text: row[key])
  };
  final from = <String, String>{};
  bool reuse = false;
  final route = DialogRoute<bool>(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setDialog) {
            return AlertDialog(
                scrollable: true,
                title: Text(t('Order ${index + 1}', 'الطلب ${index + 1}')),
                content: SizedBox(
                    width: 420,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!all && row['name'].isNotEmpty)
                            Text(row['name'], style: reviewTitle),
                          for (final key in keys) ...[
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: inputs[key],
                              keyboardType: switch (key) {
                                'phone' => TextInputType.phone,
                                'cod_omr' ||
                                'latitude' ||
                                'longitude' =>
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                                'carrier_id' ||
                                'branch_id' =>
                                  TextInputType.number,
                                _ => TextInputType.text,
                              },
                              maxLines: const {
                                'address',
                                'delivery_notes',
                                'contents'
                              }.contains(key)
                                  ? 3
                                  : 1,
                              decoration: InputDecoration(
                                labelText: excelFieldLabel(key, ar),
                                helperMaxLines: 3,
                                helperText:
                                    row[key].isEmpty && row.choices(key).isEmpty
                                        ? null
                                        : problems[key],
                              ),
                              onChanged: (_) {
                                if (from.containsKey(key)) {
                                  setDialog(() => from.remove(key));
                                }
                              },
                            ),
                            if (row.choices(key).isNotEmpty)
                              Wrap(spacing: 6, children: [
                                for (final choice in row.choices(key))
                                  ActionChip(
                                      label: Text(choice),
                                      onPressed: () =>
                                          inputs[key]!.text = choice),
                              ]),
                            if (row.extra.isNotEmpty &&
                                ExcelOrderDraft.requiredKeys.contains(key) &&
                                problems.containsKey(key))
                              Wrap(spacing: 6, children: [
                                for (final entry in row.extra.entries)
                                  if (row.canReuse(key, entry.key))
                                    ActionChip(
                                      label: Text(entry.value,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis),
                                      onPressed: () => setDialog(() {
                                        from[key] = entry.key;
                                        inputs[key]!.text = entry.value;
                                      }),
                                    ),
                              ]),
                          ],
                          if (from.isNotEmpty && review.rows.length > 1)
                            CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: reuse,
                                title: Text(t(
                                    'Use the same Excel fields for other blank orders',
                                    'استخدم نفس حقول Excel لإكمال البيانات الناقصة في الطلبات الأخرى')),
                                onChanged: (v) =>
                                    setDialog(() => reuse = v == true)),
                        ])),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(t('Cancel', 'إلغاء'))),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(t('Save', 'حفظ'))),
                ]);
          }));
  final saved = await Navigator.of(context).push(route);
  if (saved == true) {
    if (reuse) {
      for (final e in from.entries) {
        review.fillFrom(e.key, e.value);
      }
    }
    review.edit(row, {
      for (final e in inputs.entries)
        if (e.value.text.trim() != row[e.key]) e.key: e.value.text,
    });
  }
  // Wait until the dialog has finished its closing animation.
  await route.completed;
  for (final c in inputs.values) {
    c.dispose();
  }
}
