import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_client.dart';
import '../../masar_ai/data/cloud_chat.dart';
import '../../masar_ai/data/excel_headings.dart';
import '../data/bulk_excel.dart';
import '../data/excel_review.dart';
import '../data/import_companies.dart';
import 'excel_order_editor.dart';
import 'import_company_picker.dart';
import 'review_style.dart';

class ExcelImportScreen extends StatefulWidget {
  const ExcelImportScreen(this.review,
      {required this.onContinue,
      required this.choosePlace,
      required this.replaceFile,
      this.client,
      this.importNotice,
      this.choosePickup,
      this.busy = false,
      this.pending = false,
      this.error,
      this.createChat = CloudChat.new,
      super.key});
  final ExcelReview review;
  final ApiClient? client;
  final String? importNotice;
  final ValueChanged<ExcelOrderDraft>? choosePickup;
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
  final _search = TextEditingController();
  String _term = '';
  ImportCompanies? _companies;
  bool _loading = false;
  bool get _live => widget.client != null;

  @override
  void initState() {
    super.initState();
    if (_live) _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final result = await ImportCompanies.load(widget.client!);
      if (!mounted) return;
      _companies = result.rates.isEmpty ? null : result;
    } catch (_) {
      _companies = null;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _chooseCompany([ExcelOrderDraft? row]) async {
    final companies = _companies;
    if (companies == null || locked) return;
    await chooseImportCompany(
        context, companies, row == null ? review.rows : [row],
        bulk: row == null);
    if (mounted) setState(() {});
  }

  bool _needsCompany(ExcelOrderDraft row) =>
      _live && _companies?.match(row) == null;

  bool _needsPickup(ExcelOrderDraft row) =>
      review.multiplePickups && review.pickupFor(row) == null;

  Widget _companyTile(ExcelOrderDraft row) {
    final rate = _companies?.match(row);
    final original = [
      if (row['carrier_name'].isNotEmpty) row['carrier_name'],
      if (row['carrier_id'].isNotEmpty) '#${row['carrier_id']}',
    ].join(' ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.local_shipping_outlined),
      title:
          Text(rate?.name ?? t('Choose delivery company', 'اختر شركة التوصيل')),
      subtitle: rate != null
          ? Text(importRateLabel(rate, ar))
          : original.isEmpty
              ? null
              : Text(_companies == null
                  ? original
                  : t('Check company · $original',
                      'تحقق من الشركة · $original')),
      trailing: const Icon(Icons.expand_more),
      onTap: locked || _companies == null ? null : () => _chooseCompany(row),
    );
  }

  @override
  void dispose() {
    _search.dispose();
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
                t('Only the headings below are sent to Cloudflare for this step. Check they contain no customer details.',
                    'سيتم إرسال العناوين أدناه فقط إلى Cloudflare لهذه الخطوة. تأكد من عدم وجود بيانات عملاء فيها.'),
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
    final blanks = review.rows.where(ImportCompanies.unassigned).length;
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
      if (widget.importNotice case final note?)
        Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(note, style: reviewNote)),
      if (!review.multiplePickups ||
          review.rows.any((row) => row['pickup_address'].isEmpty))
        Card(
            child: ListTile(
                leading: const Icon(Icons.my_location),
                title: Text(excelFieldLabel('pickup_address', ar)),
                subtitle: Text([
                  original ??
                      (address.isEmpty
                          ? t('Choose pickup', 'اختر موقع الاستلام')
                          : address),
                  if (review.multiplePickups)
                    t('For orders without a pickup address.',
                        'للطلبات بدون عنوان استلام.'),
                  if (review.pickupApproximate)
                    t('Approximate location', 'موقع تقريبي'),
                  if (review.common('pickup_name').isNotEmpty)
                    review.common('pickup_name'),
                  if (review.contactPhone.isNotEmpty) review.contactPhone,
                ].join('\n')),
                trailing: const Icon(Icons.chevron_right),
                onTap: locked ? null : () => widget.choosePlace(null))),
      if (_live)
        if (_loading)
          const LinearProgressIndicator()
        else if (_companies == null)
          TextButton.icon(
              icon: const Icon(Icons.refresh),
              onPressed: locked ? null : _loadCompanies,
              label: Text(t('No delivery companies available. Retry',
                  'لا توجد شركات توصيل متاحة. أعد المحاولة')))
        else if (blanks != 0)
          Card(
              child: ListTile(
            leading: const Icon(Icons.local_shipping_outlined),
            title: Text(t('Choose delivery company', 'اختر شركة التوصيل')),
            subtitle: Text(
                t('$blanks orders without a company', '$blanks طلب بلا شركة')),
            trailing: const Icon(Icons.expand_more),
            onTap: locked ? null : () => _chooseCompany(),
          )),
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
      if (_live && count > 5) ...[
        const SizedBox(height: 6),
        TextField(
          controller: _search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: t('Find a recipient, phone or address',
                'البحث بالاسم أو الهاتف أو العنوان'),
            suffixIcon: _term.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _search.clear();
                      _term = '';
                    }),
                  ),
          ),
          onChanged: (value) =>
              setState(() => _term = value.trim().toLowerCase()),
        ),
        if (_term.isNotEmpty)
          Text(
              t('Confirmation includes all $count orders.',
                  'يشمل التأكيد كل الطلبات وعددها $count.'),
              style: reviewNote),
      ],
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
                    if (!_live) 'carrier_id',
                    if (review.common('pickup_name').isEmpty) 'pickup_name',
                    if (review.contactPhone.isEmpty) 'pickup_phone'
                  ])
                    if (row[key].isNotEmpty)
                      Text('${excelFieldLabel(key, ar)} · ${row[key]}',
                          style: reviewNote),
                  if (review.multiplePickups)
                    ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(excelFieldLabel('pickup_address', ar)),
                        subtitle: Text(review.pickupFor(row)?.name ??
                            row['pickup_address']),
                        trailing: const Icon(Icons.edit_location_alt_outlined),
                        onTap: locked
                            ? null
                            : () => widget.choosePickup?.call(row)),
                  if (_live) _companyTile(row),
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
                                ? t('Choose destination', 'اختر وجهة التوصيل')
                                : [
                                    if (approximate) t('Approximate', 'تقريبي'),
                                    '${pin.latitude.toStringAsFixed(5)}, ${pin.longitude.toStringAsFixed(5)}',
                                  ].join(' · ')))),
                ])));
  }

  @override
  Widget build(BuildContext context) {
    final missingDetails = review.rows
        .where((r) => review.incomplete(r) || _needsPickup(r))
        .toSet();
    final incomplete = review.rows
        .where((r) => missingDetails.contains(r) || _needsCompany(r))
        .toList();
    final missingCompany = incomplete.where(_needsCompany).firstOrNull;
    final bulk = review.rows.any(ImportCompanies.unassigned);
    final filtered = _incompleteOnly && incomplete.isNotEmpty;
    final source = filtered ? incomplete : review.rows;
    final rows = _term.isEmpty
        ? source
        : source
            .where((r) => [r['name'], r['phone'], r['address'], r['contents']]
                .join(' ')
                .toLowerCase()
                .contains(_term))
            .toList();
    final next = missingDetails.firstOrNull;
    final action = widget.pending
        ? t('Retry', 'إعادة المحاولة')
        : next != null
            ? t('Complete order ${review.rows.indexOf(next) + 1}',
                'أكمل الطلب ${review.rows.indexOf(next) + 1}')
            : !review.multiplePickups && review.pickup == null
                ? t('Choose pickup', 'اختر موقع الاستلام')
                : missingCompany != null
                    ? _companies == null
                        ? t('Load delivery companies', 'تحميل شركات التوصيل')
                        : t('Choose delivery company', 'اختر شركة التوصيل')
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
                          itemCount: rows.isEmpty ? 2 : 1 + rows.length,
                          itemBuilder: (context, i) => i == 0
                              ? _header(incomplete)
                              : rows.isEmpty
                                  ? Text(t('No matching orders.',
                                      'لا توجد طلبات مطابقة.'))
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
                                      if (_needsPickup(next)) {
                                        widget.choosePickup?.call(next);
                                      } else if (next.problems.isEmpty) {
                                        widget.choosePlace(next);
                                      } else {
                                        _edit(next);
                                      }
                                      return;
                                    }
                                    if (!review.multiplePickups &&
                                        review.pickup == null) {
                                      widget.choosePlace(null);
                                      return;
                                    }
                                    if (missingCompany != null) {
                                      if (_companies == null) {
                                        _loadCompanies();
                                      } else {
                                        _chooseCompany(
                                            bulk ? null : missingCompany);
                                      }
                                      return;
                                    }
                                    // A unique company name resolves to a real
                                    // carrier ID only after every order is valid.
                                    if (_companies case final directory?) {
                                      for (final row in review.rows) {
                                        directory.match(row)!.assign(row);
                                      }
                                    }
                                    widget.onContinue();
                                  },
                            child: Text(action)),
                      ]))),
        ));
  }
}
