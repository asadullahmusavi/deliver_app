import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/portal_style.dart';
import '../data/order_document.dart';

/// Keep the system picker on a user gesture, including in Chrome.
Future<PlatformFile?> chooseOrderAttachment(BuildContext context, bool arabic) {
  String t(String en, String ar) => arabic ? ar : en;
  return showModalBottomSheet<PlatformFile>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        var choosing = false;
        var failed = false;
        return StatefulBuilder(builder: (context, rebuild) {
          Future<void> pick(List<String> types) async {
            if (choosing) return;
            rebuild(() {
              choosing = true;
              failed = false;
            });
            try {
              final result = await FilePicker.pickFiles(
                  type: FileType.custom, allowedExtensions: types);
              if (!context.mounted) return;
              if (result.isNotEmpty) {
                Navigator.pop(context, result.single);
                return;
              }
            } catch (_) {
              failed = true;
            }
            if (context.mounted) rebuild(() => choosing = false);
          }

          return SafeArea(
              top: false,
              child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t('Attach orders', 'إرفاق الطلبات'),
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(t('Up to 200 orders · 12 MB · No template needed',
                            'حتى ٢٠٠ طلب · ١٢ ميغابايت · لا حاجة إلى قالب')),
                        ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.table_chart_outlined,
                                color: PortalStyle.blue),
                            title: Text(t('Excel or spreadsheet',
                                'Excel أو جدول بيانات')),
                            subtitle: const Text(
                                'XLSX, XLS, XLSM, XLSB, CSV, TSV, ODS, XML'),
                            enabled: !choosing,
                            onTap: () => pick(OrderDocument.spreadsheets)),
                        ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.picture_as_pdf_outlined,
                                color: PortalStyle.blue),
                            title: Text(t('PDF document', 'ملف PDF')),
                            subtitle: Text(t('Text, tables or scanned pages',
                                'نصوص أو جداول أو صفحات ممسوحة ضوئياً')),
                            enabled: !choosing,
                            onTap: () => pick(OrderDocument.pdf)),
                        if (choosing) const LinearProgressIndicator(),
                        if (failed)
                          Text(t(
                              'Could not open the file picker. Please retry.',
                              'تعذّر فتح منتقي الملفات. حاول مجدداً.')),
                        Text(
                            t('Masar reads your file on the server. Scanned or complex PDFs go to Cloudflare AI, including customer details. Review all orders before payment.',
                                'يقرأ مسار الملف على الخادم. تُرسل ملفات PDF الممسوحة أو المعقدة إلى Cloudflare AI بما فيها بيانات العملاء. راجع الطلبات قبل الدفع.'),
                            style: Theme.of(context).textTheme.bodySmall),
                      ])));
        });
      });
}
