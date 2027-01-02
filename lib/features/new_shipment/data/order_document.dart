import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../masar_ai/data/cloud_chat.dart';
import '../../masar_ai/data/order_layout_ai.dart';
import 'bulk_excel.dart';
import 'excel_review.dart';

/// Read the document once, detect each layout, then hand the merchant a
/// single editable batch. Only the payment screen can submit a booking.
class OrderDocument {
  OrderDocument(this.client, this.chat, {required this.arabic});

  final ApiClient client;
  final ChatApi chat;
  final bool arabic;

  static const maxBytes = 12 * 1024 * 1024;
  static const spreadsheets = [
    'xlsx',
    'xls',
    'xlsm',
    'xlsb',
    'xlt',
    'xltx',
    'xltm',
    'csv',
    'tsv',
    'ods',
    'xml'
  ];
  static const pdf = ['pdf'];
  String _t(String en, String ar) => arabic ? ar : en;

  Future<({OrderSheet sheet, String? notice})> read(
      String extension, Uint8List bytes) async {
    final format = extension.toLowerCase();
    if (![...spreadsheets, ...pdf].contains(format)) _error('unsupported');
    if (bytes.isEmpty) _error('empty');
    if (bytes.length > maxBytes) _error('too_large');

    final tables = <List<ExcelRow>>[];
    // Simple XLSX files require no file transfer or server-side dependencies.
    if (format == 'xlsx' && bytes.length <= bulkExcelMaxBytes) {
      try {
        final book = ExcelWorkbook.open(bytes, arabic: arabic);
        for (var i = 0; i < book.sheetNames.length; i++) {
          final rows = book.read(i);
          if (rows.isNotEmpty) tables.add(rows);
        }
        if (tables.isEmpty) _error('empty');
      } on FormatException {
        // Complex exports may contain cached formulas or embedded objects.
        // Retry the entire file so partially read workbooks are not duplicated.
        tables.clear();
      }
    }
    if (tables.isEmpty) {
      try {
        // Only the Masar endpoint receives the document. Never include
        // a customer's original filename in the request.
        final result = await client.postJson(ApiEndpoints.aiCompose,
            data: FormData.fromMap({
              'document':
                  MultipartFile.fromBytes(bytes, filename: 'orders.$format'),
            }));
        final decoded = result['tables'];
        if (decoded is! List || decoded.isEmpty) _error('unreadable');
        var totalRows = 0;
        for (final table in decoded) {
          if (table is! Map || table['rows'] is! List) _error('unreadable');
          final rows = <ExcelRow>[];
          for (final (index, cells) in (table['rows'] as List).indexed) {
            if (cells is! List || cells.length > 128) _error('too_large');
            final values = <String, String>{};
            for (final (i, cell) in cells.indexed) {
              if (cell is! String) _error('unreadable');
              if (cell.length > 2048) _error('too_large');
              if (cell.trim().isNotEmpty) values[_column(i)] = cell.trim();
            }
            if (values.isEmpty) continue;
            if (++totalRows > 500) _error('too_large');
            rows.add(ExcelRow(index + 1, values));
          }
          if (rows.isNotEmpty) tables.add(rows);
        }
      } on AppException catch (e) {
        if (e.statusCode == 413) _error('too_large');
        if (e.statusCode == 403 || e.statusCode == 401) _error('merchant');
        if (e.statusCode == 429) _error('busy');
        if (e.statusCode == 404) _error('dependency');
        if (e.code == 'receiveTimeout') _error('timeout');
        _error(e.code?.replaceFirst('document_', '') ?? '');
      }
    }
    if (tables.isEmpty) _error('empty');
    final ai = OrderLayoutAI(chat);
    final sheets = <OrderSheet>[];
    for (final table in tables) {
      final sheet = await ai.detect(OrderSheet(table, arabic: arabic));
      if (sheet.data.isEmpty) continue;
      sheets.add(sheet);
    }
    if (sheets.isEmpty) _error('empty');
    final notices = [
      if (ai.applied)
        _t('Masar AI matched columns. Check the imported details.',
            'طابق مسار الذكي الأعمدة. راجع البيانات المستوردة.'),
      if (ai.unavailable)
        _t('AI was unavailable for some fields. Check the detected details.',
            'تعذّر تحليل بعض الحقول بالذكاء الاصطناعي. راجع البيانات المكتشفة.'),
      if (format == 'pdf')
        _t('Compare the order count, numbers and amounts with the PDF.',
            'طابق عدد الطلبات والأرقام والمبالغ مع ملف PDF.'),
    ];
    return (
      sheet: _merge(sheets),
      notice: notices.isEmpty ? null : notices.join(' ')
    );
  }

  static String _column(int n) =>
      (n >= 26 ? _column(n ~/ 26 - 1) : '') + String.fromCharCode(65 + n % 26);

  // Do not align different worksheets by column position. Two columns with
  // the same meaning in one row must still be visible for conflict resolution.
  OrderSheet _merge(List<OrderSheet> sheets) {
    if (sheets.length == 1) return sheets.single;
    final headers = <String, String>{};
    final mapping = <String, String>{};
    final slots = <(String?, String, int), String>{};
    final rows = <ExcelRow>[ExcelRow(1, headers)];
    for (final sheet in sheets) {
      if (sheet.header < 0) ExcelReview(sheet);
      final counts = <(String?, String), int>{};
      final destinations = <String, String>{};
      for (final c in sheet.columns) {
        final field = sheet.mapping[c];
        final title = sheet.label(c);
        final key = (field, field == null ? (title.isEmpty ? c : title) : '');
        final nth = counts.update(key, (n) => n + 1, ifAbsent: () => 1);
        final target = slots
            .putIfAbsent((key.$1, key.$2, nth), () => _column(slots.length));
        headers[target] = title.isNotEmpty
            ? title
            : (field == null ? c : excelFieldLabel(field, arabic));
        if (field != null) mapping[target] = field;
        destinations[c] = target;
      }
      for (final row in sheet.data) {
        rows.add(ExcelRow(rows.length + 1, {
          for (final cell in row.cells.entries)
            destinations[cell.key]!: cell.value
        }));
      }
    }
    final merged = OrderSheet(rows, arabic: arabic, headerIndex: 0);
    merged.mapping
      ..clear()
      ..addAll(mapping);
    return merged;
  }

  Never _error(String reason) => throw FormatException(switch (reason) {
        'unsupported' => _t('Choose an Excel workbook, spreadsheet or PDF.',
            'اختر ملف Excel أو جدول بيانات أو PDF.'),
        'empty' => _t('No orders found in this file.',
            'لم يتم العثور على طلبات في الملف.'),
        'merchant' => _t('Sign in as an approved merchant.',
            'سجّل الدخول بحساب تاجر معتمد.'),
        'too_large' => _t(
            'Use a file up to 12 MB, 200 orders and 128 columns. Split larger files.',
            'الحد الأقصى ١٢ ميغابايت و٢٠٠ طلب و١٢٨ عموداً. قسّم الملفات الأكبر.'),
        'dependency' => _t(
            'The document reader needs setup on the Masar server. You can still use a simple .xlsx file.',
            'يجب إعداد قارئ الملفات على خادم مسار. يمكنك استخدام ملف ‎.xlsx بسيط.'),
        'ocr_required' => _t(
            'This scanned PDF needs text recognition on the server. Try a PDF with selectable text.',
            'يتطلب هذا الملف الممسوح ضوئياً التعرّف على النص على الخادم. جرّب ملف PDF بنص قابل للتحديد.'),
        'ocr_failed' => _t(
            'Some pages could not be read. Use a clearer scan or a text PDF.',
            'تعذّرت قراءة بعض الصفحات. استخدم صورة أوضح أو ملف PDF نصياً.'),
        'busy' => _t('Please wait before importing another file.',
            'يرجى الانتظار قبل استيراد ملف آخر.'),
        'timeout' => _t(
            'Reading took too long. Split the file into smaller parts.',
            'استغرقت القراءة وقتاً طويلاً. قسّم الملف لأجزاء أصغر.'),
        'unreadable' => _t(
            'Could not read this file. Check it opens without a password.',
            'تعذّرت قراءة الملف. تأكد من إمكانية فتحه من دون كلمة مرور.'),
        _ => _t(
            'Could not reach the document reader. Check your connection and retry.',
            'تعذّر الاتصال بقارئ الملفات. تحقق من الاتصال وحاول مجدداً.'),
      });
}
