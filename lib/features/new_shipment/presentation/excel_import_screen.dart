import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../masar_ai/data/cloud_chat.dart';
import '../../masar_ai/data/excel_headings.dart';
import '../data/bulk_excel.dart';
import 'review_style.dart';

/// Columns are matched locally. A merchant can fix the suggestions without
/// changing the source file or sending an order to the chat service.
class ExcelImportScreen extends StatefulWidget {
  const ExcelImportScreen(this.workbook,
      {required this.arabic, this.createChat = CloudChat.new, super.key});
  final ExcelWorkbook workbook;
  final bool arabic;
  final ChatApi Function() createChat;

  @override
  State<ExcelImportScreen> createState() => _ExcelImportState();
}

class _ExcelImportState extends State<ExcelImportScreen> {
  int _index = 0;
  OrderSheet? _sheet;
  String? _error, _advice;
  bool _busy = false;
  final _contents = TextEditingController();
  final _reviewed = <String>{};
  final _suggested = <String>{};
  bool get ar => widget.arabic;
  String t(String en, String arabic) => ar ? arabic : en;
  List<String> get names => widget.workbook.sheetNames;

  @override
  void initState() {
    super.initState();
    _read(0);
  }

  @override
  void dispose() {
    _contents.dispose();
    super.dispose();
  }

  void _read(int index, {int? header}) {
    _index = index;
    _contents.clear();
    _reviewed.clear();
    _suggested.clear();
    _error = _advice = null;
    try {
      final rows = header == null ? widget.workbook.read(index) : _sheet!.rows;
      _sheet = OrderSheet(rows, arabic: ar, headerIndex: header);
    } on FormatException catch (e) {
      _sheet = null;
      _error = e.message;
    }
  }

  Future<void> _ask(OrderSheet sheet, ExcelHeadings request) async {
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
      _error = _advice = null;
    });
    final api = widget.createChat();
    try {
      final fields = await request.suggest(api);
      if (!mounted) return;
      final results = <String, String>{};
      for (final entry in fields.entries) {
        final key = entry.value;
        if (sheet.mapping.containsValue(key) ||
            fields.values.where((v) => v == key).length != 1) {
          continue;
        }
        results[entry.key] = key;
      }
      sheet.mapping.addAll(results);
      _suggested.addAll(results.keys);
      _advice = results.isEmpty
          ? t('No clear matches. Select the fields below.',
              'لم نجد تطابقاً واضحاً. اختر الحقول أدناه.')
          : t('Check the highlighted suggestions before importing.',
              'تحقق من الاقتراحات المميزة قبل الاستيراد.');
    } catch (_) {
      _advice = t(
          'Masar AI could not suggest more fields. You can still match them below.',
          'تعذّر اقتراح حقول أخرى. يمكنك تحديدها يدوياً أدناه.');
    } finally {
      api.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _use(OrderSheet sheet) async {
    FocusScope.of(context).unfocus();
    while (mounted) {
      try {
        final result = sheet.orders(defaultContents: _contents.text);
        Navigator.pop(context, result);
        return;
      } on OrderRowProblem catch (e) {
        final row = sheet.rows.firstWhere((r) => r.number == e.row);
        final values = {
          for (final col in sheet.mapping.keys) col: sheet.value(row, col)
        };
        final save = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
                  title: Text(t(
                      'Check row ${row.number}', 'تحقق من الصف ${row.number}')),
                  scrollable: true,
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(e.message, style: const TextStyle(color: Colors.red)),
                    for (final entry in sheet.mapping.entries)
                      Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: TextFormField(
                            initialValue: values[entry.key],
                            decoration: InputDecoration(
                                labelText: excelFieldLabel(entry.value, ar)),
                            onChanged: (v) => values[entry.key] = v,
                          )),
                  ]),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(t('Back to columns', 'العودة للأعمدة'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(t('Check again', 'تحقق مجدداً'))),
                  ],
                ));
        if (save != true || !mounted) return;
        setState(() => sheet.correct(row.number, values));
      } on FormatException catch (e) {
        setState(() => _error = e.message);
        return;
      }
    }
  }

  Widget _choice<T>(
          {required String title,
          required T value,
          required Map<T, String> options,
          required ValueChanged<T> change,
          String? keyName}) =>
      DropdownButtonFormField<T>(
        key: ValueKey((keyName ?? title, _index, _sheet?.header, value)),
        initialValue: value,
        isExpanded: true,
        menuMaxHeight: 340,
        decoration: InputDecoration(labelText: title),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(
                value: e.key,
                child: Text(e.value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14)))
        ],
        onChanged: _busy
            ? null
            : (v) {
                if (v != null) {
                  setState(() {
                    _error = null;
                    change(v);
                  });
                }
              },
      );

  Widget _column(OrderSheet sheet, String letter) {
    final label = sheet.label(letter);
    final example = sheet.sample(letter);
    final suggested = _suggested.contains(letter);
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    if (suggested)
                      const Icon(Icons.auto_awesome,
                          color: Colors.blue, size: 18),
                    Expanded(
                        child: Text(label.isEmpty ? letter : '$letter · $label',
                            style: reviewTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis)),
                  ]),
                  if (example.isNotEmpty)
                    Text(example,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: reviewNote),
                  const SizedBox(height: 12),
                  _choice<String>(
                    keyName: letter,
                    title: t('Masar field', 'حقل مسار'),
                    value: sheet.mapping[letter] ?? '',
                    options: {
                      '': t('Ignore column', 'تجاهل العمود'),
                      for (final key in excelFields.keys)
                        key: excelFieldLabel(key, ar)
                    },
                    change: (v) {
                      _reviewed.add(letter);
                      _suggested.remove(letter);
                      if (v.isEmpty) {
                        sheet.mapping.remove(letter);
                      } else {
                        sheet.mapping[letter] = v;
                      }
                    },
                  ),
                ])));
  }

  Widget _summary(OrderSheet sheet) {
    final contents = sheet.mapping.entries
        .where((e) => e.value == 'contents')
        .firstOrNull
        ?.key;
    final missingContents = contents == null ||
        sheet.data.any((row) => sheet.value(row, contents).isEmpty);
    final unmatched = ExcelHeadings({
      if (sheet.header >= 0)
        for (final col in sheet.columns)
          if (!sheet.mapping.containsKey(col) && !_reviewed.contains(col))
            col: sheet.label(col)
    });
    final skipped = sheet.columns.length - sheet.mapping.length;
    final count = sheet.data.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _choice<int>(
          title: t('Heading row', 'صف العناوين'),
          value: sheet.header,
          options: {
            -1: t('No headings · keep the first row',
                'بدون عناوين · تضمين الصف الأول'),
            for (final (i, r) in sheet.rows.take(20).indexed)
              i: '${r.number} · ${r.cells.values.take(3).join(' / ')}'
          },
          change: (i) => _read(_index, header: i)),
      const SizedBox(height: 12),
      Text(
          t('${count == 1 ? "1 order" : "$count orders"} · ${sheet.mapping.length} matched · $skipped ignored',
              '$count طلب · ${sheet.mapping.length} مطابق · $skipped متجاهَل'),
          style: reviewTitle),
      const SizedBox(height: 6),
      if (sheet.header == -1)
        Text(
            t('No clear headings found. Choose a heading row above or match the columns using the examples below.',
                'لم نحدد صف العناوين. اختره أعلاه أو طابق الأعمدة حسب الأمثلة أدناه.'),
            style: reviewNote),
      Text(
          t('Check the matches below. Use “Cash to collect” only for money the driver must collect.',
              'راجع الأعمدة أدناه. اختر مبلغ التحصيل بالريال العماني فقط للمبلغ المطلوب من السائق تحصيله.'),
          style: reviewNote),
      if (missingContents)
        Padding(
            padding: const EdgeInsets.only(top: 14),
            child: TextField(
                controller: _contents,
                maxLength: 500,
                enabled: !_busy,
                decoration: InputDecoration(
                    labelText: t(
                        'Default parcel contents', 'المحتويات عند غياب الوصف'),
                    hintText: t('e.g. Clothes', 'مثلاً ملابس')))),
      if (AppEnv.cloudChat && unmatched.labels.isNotEmpty)
        Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
                onPressed: _busy ? null : () => _ask(sheet, unmatched),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text(t('Ask AI about unmatched columns',
                    'اسأل الذكاء عن الأعمدة غير المطابقة')))),
      if (_advice != null) Text(_advice!, style: reviewNote),
      const SizedBox(height: 12),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final sheet = _sheet;
    return Theme(
        data: reviewTheme(context),
        child: Scaffold(
          appBar: AppBar(title: Text(t('Check columns', 'مراجعة الأعمدة'))),
          body: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: ListView.builder(
                        padding: reviewInset,
                        itemCount: 1 + (sheet?.columns.length ?? 0),
                        itemBuilder: (context, i) {
                          if (i > 0) {
                            return _column(sheet!, sheet.columns[i - 1]);
                          }
                          return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (names.length > 1)
                                  Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: _choice<int>(
                                          title: t('Worksheet', 'ورقة العمل'),
                                          value: _index,
                                          options: names.asMap(),
                                          change: (i) => _read(i))),
                                if (sheet != null) _summary(sheet),
                              ]);
                        },
                      )))),
          bottomNavigationBar: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_error != null)
                          Text(_error!,
                              style: const TextStyle(color: Colors.red)),
                        if (_busy) const LinearProgressIndicator(),
                        FilledButton(
                            onPressed: sheet == null || _busy
                                ? null
                                : () => _use(sheet),
                            child: Text(t(
                                sheet?.data.length == 1
                                    ? 'Use 1 order'
                                    : 'Use ${sheet?.data.length ?? 0} orders',
                                'استخدام ${sheet?.data.length ?? 0} طلب'))),
                      ]))),
        ));
  }
}
