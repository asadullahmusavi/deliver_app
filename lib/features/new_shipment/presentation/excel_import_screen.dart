import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../masar_ai/data/cloud_chat.dart';
import '../../masar_ai/data/excel_headings.dart';
import '../data/bulk_excel.dart';
import '../data/excel_review.dart';
import 'excel_order_editor.dart';
import 'review_style.dart';

class ExcelImportScreen extends StatefulWidget {
  const ExcelImportScreen(this.review,
      {required this.onContinue,
      required this.choosePlace,
      required this.replaceFile,
      this.busy = false,
      this.pending = false,
      this.error,
      this.createChat = CloudChat.new,
      super.key});
  final ExcelReview review;
  final bool busy, pending;
  final String? error;
  final VoidCallback onContinue, replaceFile;
  final ValueChanged<ExcelOrderDraft?> choosePlace;
  final ChatApi Function() createChat;

  @override
  State<ExcelImportScreen> createState() => _ExcelImportState();
}

class _ExcelImportState extends State<ExcelImportScreen> {
  ExcelReview get review => widget.review;
  bool get ar => review.sheet.arabic;
  String t(String en, String arabic) => ar ? arabic : en;
  String? _advice;
  bool _busy = false, _incompleteOnly = false;
  bool get locked => _busy || widget.busy || widget.pending;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _ask(ExcelHeadings request) async {
    final consent = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(t('Share these headings?', 'مشاركة هذه العناوين؟')),
              content: SingleChildScrollView(
                  child: Text([
                t('Masar AI will send only the labels below to Cloudflare. Check they contain no customer details. The Excel file and orders stay on your device.',
                    'سيرسل مسار الذكي العناوين أدناه فقط إلى Cloudflare. تأكد من عدم وجود بيانات عملاء فيها. يبقى ملف Excel والطلبات على جهازك.'),
                '',
                for (final item in request.labels.entries)
                  '${item.key} · ${item.value}'
              ].join('\n'))),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(t('Cancel', 'إلغاء'))),
                FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(t('Send headings', 'إرسال العناوين'))),
              ],
            ));
    if (!mounted || consent != true) return;
    setState(() {
      _busy = true;
      _advice = null;
    });
    final api = widget.createChat();
    try {
      final fields = await request.suggest(api);
      if (!mounted) return;
      setState(() {
        review.applySuggestions(fields);
        _advice =
            t('Please check the order details.', 'يرجى مراجعة بيانات الطلبات.');
      });
    } catch (_) {
      _advice =
          t('Enter any missing details below.', 'أدخل البيانات الناقصة أدناه.');
    } finally {
      api.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(ExcelOrderDraft row, {bool all = false}) async {
    await editExcelOrder(context, review, row, review.rows.indexOf(row),
        all: all);
    if (mounted) setState(() {});
  }

  Future<void> _contents() async {
    var text = '';
    final result = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
                title:
                    Text(t('Fill blank descriptions', 'إكمال الأوصاف الناقصة')),
                scrollable: true,
                content: TextFormField(
                    autofocus: true,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: InputDecoration(
                        labelText: excelFieldLabel('contents', ar)),
                    onChanged: (v) => text = v),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: Text(t('Cancel', 'إلغاء'))),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, text),
                      child: Text(t('Apply', 'تطبيق'))),
                ]));
    if (result != null && mounted) setState(() => review.fillContents(result));
  }

  Widget _header(List<ExcelOrderDraft> incomplete) {
    final sheet = review.sheet;
    final count = review.rows.length;
    final request = ExcelHeadings({
      if (sheet.header >= 0)
        for (final col in sheet.columns)
          if (!sheet.mapping.containsKey(col)) col: sheet.label(col)
    });
    final address = review.common('pickup_address');
    final original = review.pickup?.name;
    final missing = incomplete.length;
    final emptyContents = incomplete.where((r) => r['contents'].isEmpty).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(
          child: ListTile(
              leading: const Icon(Icons.my_location),
              title: Text(excelFieldLabel('pickup_address', ar)),
              subtitle: Text([
                original ??
                    (address.isEmpty
                        ? t('Choose a pickup for all orders',
                            'اختر موقع الاستلام لجميع الطلبات')
                        : address),
                if (review.multiplePickups)
                  t('Different pickup addresses in Excel. Choose one pickup for this batch.',
                      'توجد عناوين استلام مختلفة في الملف. اختر موقعاً واحداً لهذه المجموعة.'),
                if (review.pickupApproximate)
                  t('Approximate location', 'موقع تقريبي'),
                if (review.common('pickup_name').isNotEmpty)
                  review.common('pickup_name'),
                if (review.contactPhone.isNotEmpty) review.contactPhone,
              ].join('\n')),
              trailing: const Icon(Icons.chevron_right),
              onTap: locked ? null : () => widget.choosePlace(null))),
      Text(t(count == 1 ? '1 order' : '$count orders', '$count طلب'),
          style: reviewTitle),
      if (review.approximate.isNotEmpty)
        Text(
            t('Check approximate map pins before continuing.',
                'تحقق من المواقع التقريبية قبل المتابعة.'),
            style: reviewNote),
      if (missing > 0) ...[
        const SizedBox(height: 4),
        Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                  selected: _incompleteOnly,
                  onSelected: (v) => setState(() => _incompleteOnly = v),
                  label: Text(t(
                      'Needs details ($missing)', 'بحاجة لبيانات ($missing)'))),
              if (emptyContents > 1)
                TextButton(
                    onPressed: locked ? null : _contents,
                    child: Text(
                        t('Fill blank descriptions', 'إكمال الأوصاف الناقصة'))),
              if (AppEnv.cloudChat &&
                  request.labels.isNotEmpty &&
                  incomplete.any((row) =>
                      ExcelOrderDraft.requiredKeys.any((k) => row[k].isEmpty)))
                TextButton.icon(
                    onPressed: locked ? null : () => _ask(request),
                    icon: const Icon(Icons.auto_awesome, size: 17),
                    label: Text(t('Find details with Masar AI',
                        'البحث عن التفاصيل بمسار الذكي'))),
            ]),
      ],
      if (_advice != null) Text(_advice!, style: reviewNote),
      const SizedBox(height: 8),
    ]);
  }

  Widget _card(ExcelOrderDraft row) {
    final index = review.rows.indexOf(row) + 1;
    final errors = row.problems;
    final pin = review.pins[row.row];
    final approximate = review.approximate.contains(row.row);
    final label = t('Order $index', 'الطلب $index');
    final extras = [
      for (final e in row.extra.entries)
        if (!ExcelOrderDraft.requiredKeys.any((k) => row[k] == e.value))
          [
            if (review.sheet.label(e.key).isNotEmpty) review.sheet.label(e.key),
            e.value
          ].join(' · '),
    ];
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(
                            row['name'].isEmpty
                                ? label
                                : '$index. ${row['name']}',
                            style: reviewTitle)),
                    IconButton(
                        onPressed: locked ? null : () => _edit(row, all: true),
                        tooltip: t('Edit order $index', 'تعديل الطلب $index'),
                        icon: const Icon(Icons.edit_outlined, size: 19)),
                  ]),
                  if (row['phone'].isNotEmpty)
                    Text(row['phone'], textDirection: TextDirection.ltr),
                  if (row['address'].isNotEmpty)
                    Text(row.deliveryAddress)
                  else if (row['delivery_notes'].isNotEmpty)
                    Text(row['delivery_notes']),
                  if (row['contents'].isNotEmpty)
                    Text(row.description)
                  else if (row['quantity'].isNotEmpty)
                    Text(
                        '${excelFieldLabel('quantity', ar)} · ${row['quantity']}'),
                  for (final key in [
                    'service',
                    'cod_omr',
                    'branch_id',
                    'carrier_id',
                    if (review.multiplePickups) 'pickup_address',
                    if (review.common('pickup_name').isEmpty) 'pickup_name',
                    if (review.contactPhone.isEmpty) 'pickup_phone'
                  ])
                    if (row[key].isNotEmpty)
                      Text('${excelFieldLabel(key, ar)} · ${row[key]}',
                          style: reviewNote),
                  if (extras.isNotEmpty)
                    Text(extras.join('\n'), style: reviewNote),
                  if (errors.isNotEmpty)
                    Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                            icon: const Icon(Icons.edit_note),
                            onPressed: locked ? null : () => _edit(row),
                            label: Text([
                              t('Complete', 'أكمل'),
                              errors.keys
                                  .map((k) => excelFieldLabel(k, ar))
                                  .join(t(', ', '، '))
                            ].join(' · ')))),
                  if (row['branch_id'].isEmpty)
                    Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                            icon: Icon(
                                pin == null
                                    ? Icons.add_location_alt_outlined
                                    : Icons.location_on_outlined,
                                size: 18),
                            onPressed:
                                locked ? null : () => widget.choosePlace(row),
                            label: Text(pin == null
                                ? t('Choose a map pin',
                                    'اختر موقعاً على الخريطة')
                                : [
                                    if (approximate) t('Approximate', 'تقريبي'),
                                    '${pin.latitude.toStringAsFixed(5)}, ${pin.longitude.toStringAsFixed(5)}',
                                  ].join(' · ')))),
                ])));
  }

  @override
  Widget build(BuildContext context) {
    final incomplete = review.rows.where(review.incomplete).toList();
    final filtered = _incompleteOnly && incomplete.isNotEmpty;
    final rows = filtered ? incomplete : review.rows;
    final next = incomplete.firstOrNull;
    final action = widget.pending
        ? t('Retry', 'إعادة المحاولة')
        : next != null
            ? t('Complete order ${review.rows.indexOf(next) + 1}',
                'أكمل الطلب ${review.rows.indexOf(next) + 1}')
            : review.pickup == null
                ? t('Choose pickup', 'اختر موقع الاستلام')
                : t('Continue to payment', 'المتابعة للدفع');
    return Theme(
        data: reviewTheme(context),
        child: Scaffold(
          appBar: AppBar(
              title: Text(t('Review & Confirm', 'المراجعة والتأكيد')),
              actions: [
                IconButton(
                    tooltip: t('Choose another file', 'اختر ملفاً آخر'),
                    icon: const Icon(Icons.attach_file),
                    onPressed: locked ? null : widget.replaceFile)
              ]),
          body: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: ListView.builder(
                          controller: _scroll,
                          padding: reviewInset,
                          itemCount: 1 + rows.length,
                          itemBuilder: (context, i) => i == 0
                              ? _header(incomplete)
                              : _card(rows[i - 1]))))),
          bottomNavigationBar: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.error != null)
                          Text(widget.error!,
                              style: const TextStyle(color: Colors.red)),
                        if (widget.busy || _busy)
                          const LinearProgressIndicator(),
                        FilledButton(
                            onPressed: widget.busy || _busy
                                ? null
                                : () {
                                    if (widget.pending) {
                                      widget.onContinue();
                                      return;
                                    }
                                    if (next != null) {
                                      if (next.problems.isEmpty) {
                                        widget.choosePlace(next);
                                      } else {
                                        _edit(next);
                                      }
                                      return;
                                    }
                                    if (review.pickup == null) {
                                      widget.choosePlace(null);
                                      return;
                                    }
                                    widget.onContinue();
                                  },
                            child: Text(action)),
                      ]))),
        ));
  }
}
