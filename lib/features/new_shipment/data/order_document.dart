import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../masar_ai/data/cloud_chat.dart';
import '../../masar_ai/data/order_layout_ai.dart';
import 'bulk_excel.dart';
import 'excel_review.dart';

/// Retry only on a temporary reader or network error. A different document
/// is needed for corrupt, oversized or password-protected files.
class RetryableDocumentError extends FormatException {
  const RetryableDocumentError(super.message);
}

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

  static String formatOf(String extension, Uint8List bytes) {
    // Android document providers sometimes supply a display name without
    // an extension. The server still validates the entire file.
    return extension.trim().isEmpty &&
            bytes.length >= 5 &&
            String.fromCharCodes(bytes, 0, 5) == '%PDF-'
        ? 'pdf'
        : extension.trim().toLowerCase();
  }

  Future<({OrderSheet sheet, String? notice})> read(
      String extension, Uint8List bytes) async {
    final format = formatOf(extension, bytes);
    if (![...spreadsheets, ...pdf].contains(format)) _error('unsupported');
    if (bytes.isEmpty) _error('empty');
    if (bytes.length > maxBytes) _error('too_large');

    final tables = <List<ExcelRow>>[];
    try {
      // The server receives only a neutral filename. Never send the upload in chat.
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
      if (e.code == 'document_pdf_limit') _error('pdf_limit');
      if (e.statusCode == 413) _error('too_large');
      if (e.statusCode == 403 || e.statusCode == 401) _error('merchant');
      if (e.statusCode == 429) _error('busy');
      if (e.statusCode == 404) _error('dependency');
      if (e.statusCode == 504 ||
          e.statusCode == 408 ||
          const {'receiveTimeout', 'sendTimeout', 'connectionTimeout'}
              .contains(e.code)) {
        _error('timeout');
      }
      if (e.code?.startsWith('document_') == true) {
        _error(e.code!.substring('document_'.length));
      }
      if (e.statusCode == 422 || e.statusCode == 400) _error('unreadable');
      _error('connection');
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
        _t('Check the order count and amounts against the PDF. Enter an 8-digit Oman phone for each recipient. Check any unfamiliar prefix before correcting it.',
            'طابق عدد الطلبات والمبالغ مع ملف PDF. أدخل رقم هاتف عُماني من ٨ أرقام لكل مستلم وتحقق من أي بادئة غير مألوفة قبل تصحيحها.'),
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

  Never _error(String reason) {
    final message = switch (reason) {
      'unsupported' => _t('Choose an Excel workbook, spreadsheet or PDF.',
          'اختر ملف Excel أو جدول بيانات أو PDF.'),
      'empty' => _t(
          'No orders found in this file.', 'لم يتم العثور على طلبات في الملف.'),
      'merchant' =>
        _t('Sign in as an approved merchant.', 'سجّل الدخول بحساب تاجر معتمد.'),
      'too_large' => _t(
          'Use a file up to 12 MB, 200 orders and 128 columns. Split larger files.',
          'الحد الأقصى ١٢ ميغابايت و٢٠٠ طلب و١٢٨ عموداً. قسّم الملفات الأكبر.'),
      'dependency' => _t('Update the Masar server to import files.',
          'حدّث خادم مسار لاستيراد الملفات.'),
      'ai_setup' => _t(
          'This PDF needs scanning. Masar AI scanning is not configured or authorized on this server. Ask the administrator to check the Cloudflare credentials, or upload the original spreadsheet.',
          'يحتاج ملف PDF هذا إلى المسح الضوئي. اطلب من المسؤول التحقق من إعدادات Cloudflare وصلاحياتها على الخادم أو أرفق جدول البيانات الأصلي.'),
      'ai_unavailable' => _t(
          'Masar AI is temporarily unavailable. Please retry this PDF later.',
          'مسار الذكي غير متاح. يرجى إعادة محاولة استيراد الملف لاحقاً.'),
      'pdf_limit' => _t(
          'Compress this PDF or split it into smaller files of up to 4 MB and 32 pages.',
          'اضغط ملف PDF أو قسّمه إلى ملفات بحد أقصى ٤ ميغابايت و٣٢ صفحة لكل ملف.'),
      'ocr_failed' => _t(
          'Some pages could not be read. Try a clearer scan or split the PDF into smaller files.',
          'تعذّرت قراءة بعض الصفحات. استخدم صورة أوضح أو قسّم الملف إلى ملفات أصغر.'),
      'busy' => _t('Please wait before importing another file.',
          'يرجى الانتظار قبل استيراد ملف آخر.'),
      'timeout' => _t(
          'Reading took too long. Retry or split the file into smaller parts.',
          'استغرقت القراءة وقتاً طويلاً. أعد المحاولة أو قسّم الملف لأجزاء أصغر.'),
      'unreadable' => _t(
          'Could not read this file. Check it opens without a password.',
          'تعذّرت قراءة الملف. تأكد من إمكانية فتحه من دون كلمة مرور.'),
      _ => _t(
          'Could not reach the document reader. Check your connection and retry.',
          'تعذّر الاتصال بقارئ الملفات. تحقق من الاتصال وحاول مجدداً.'),
    };
    if (const {'connection', 'busy', 'timeout', 'ai_unavailable'}
        .contains(reason)) {
      throw RetryableDocumentError(message);
    }
    throw FormatException(message);
  }
}
