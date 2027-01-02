import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/import_review_fields.dart';
import 'package:flutter_test/flutter_test.dart';

ExcelOrderDraft _row(String heading, String value) => OrderSheet([
      ExcelRow(1, {
        'A': 'Name',
        'B': heading,
        'C': 'From',
        'D': 'To',
        'E': 'Item',
        'F': 'Sender GSM',
        'G': 'Company'
      }),
      ExcelRow(2, {
        'A': 'Huda',
        'B': value,
        'C': 'Seeb',
        'D': 'Nizwa',
        'E': 'Tea',
        'F': '00968 ٩٧٦٥–٤٣٢١',
        'G': 'Dalli'
      }),
    ]).review().single;

void main() {
  test(
      'PDF labels, line breaks, direction marks and separators preserve digits',
      () {
    for (final raw in [
      'Tel: (+968)\u202f9123‐4567',
      '00968\u00a09123\u20114567',
      '٩٦٨ ۹۱۲۳–۴۵۶۷',
      '٩١٢٣\n٤٥٦٧',
      '\u2066+٩٦٨\u2069\u200f٩١٢٣ \u2014 ٤٥٦٧',
      'رقم الهاتف: ٩١٢٣ ٤٥٦٧',
      '☎ 9123 4567',
      '＋９６８９１２３４５６７',
      '9123.4567',
      '91,234,567',
      '٩١٬٢٣٤٬٥٦٧',
      '91234567.000',
      '9.6891234567E+10',
      '9.1234567e+07',
    ]) {
      final row = _row('Mobile phone', raw);
      expect(row['phone'], raw, reason: raw);
      expect(importedLocalPhone(raw), '91234567', reason: raw);
      expect(ImportRecipient(row, () {}).phone, '91234567', reason: raw);
      expect(row.requireOrder().phone, '+96891234567', reason: raw);
      expect(row.pickupPhone, '97654321');
      expect(row['carrier_name'], 'Dalli');
    }
  });

  test('compact headers and phone-shaped contact columns are recognized', () {
    for (final title in [
      'Ph. No.',
      'Tel No',
      'Tel.',
      'contact',
      'contact no.',
      'phone (+968)',
      'mobile #',
      'No. of customer',
      'number',
      'Customer Tel',
      'GSM 968',
      'WhatsApp No (+968)',
      'رقم المستلم',
      'رقم الاتصال',
      'تلفون',
      'رقم النقال للمستلم',
    ]) {
      final row = _row(title, '91234567');
      expect(row['phone'], '91234567', reason: title);
      expect(row.pickupPhone, '97654321', reason: title);
    }
    expect(_row('Contact', 'Shop manager')['phone'], '');
    expect(_row('Number', '12345678')['phone'], '');
    final row = OrderSheet(const [
      ExcelRow(1, {'A': 'From', 'B': 'To', 'C': 'Number'}),
      ExcelRow(2, {'A': 'Seeb', 'B': 'Nizwa', 'C': '٩١٢٣٤٥٦٧'}),
    ]).review().single;
    expect(row['phone'], '٩١٢٣٤٥٦٧');
  });

  test(
      'missing, ambiguous, truncated and foreign numbers remain for correction',
      () {
    for (final raw in [
      '',
      '9.12E+07',
      '9.12345671E7',
      '91234567.4',
      '+971 91234567',
      '91234567 / 92222222',
      '-91234567',
      '912345678',
      '9123456',
      '9123456x',
      'Invoice: 91234567',
      'Phone: 9123 - abcd',
      '91234567 ext 2',
    ]) {
      final row = _row('Phone', raw);
      expect(importedLocalPhone(raw), isNull, reason: raw);
      expect(row['phone'], raw);
      expect(row.problems.keys, contains('phone'), reason: raw);
      expect(row.requireOrder, throwsFormatException);
    }
    for (final title in [
      'Invoice',
      'Sender phone',
      'Courier phone',
      'Tracking',
      'Customer ID',
      'Amount',
      'Order Number',
      'COD',
      'Driver contact'
    ]) {
      expect(_row(title, '91234567')['phone'], isEmpty, reason: title);
    }
  });

  test(
      'equivalent text and numeric cells do not conflict or duplicate the prefix',
      () {
    final row = OrderSheet(const [
      ExcelRow(1, {'A': 'Phone', 'B': 'Mobile phone', 'C': 'Number'}),
      ExcelRow(2, {'A': '☎', 'B': '91234567', 'C': '98888888'}),
      ExcelRow(3, {'A': '+968 ٩١٢٣–٤٥٦٧', 'B': '91234567.0', 'C': '98888888'}),
    ]).review();
    expect(row.first.choices('phone'), ['☎', '91234567']);
    expect(row.last.choices('phone'), isEmpty);
    expect(row.last.extra['C'], '98888888');
    expect(row.last.problems.containsKey('phone'), isFalse);
  });

  test('a combined name and phone cell can fill both recipient inputs', () {
    final drafts = OrderSheet(const [
      ExcelRow(
          1, {'A': 'Contact details', 'B': 'To', 'C': 'From', 'D': 'Compnay'}),
      ExcelRow(2, {
        'A': 'Nora Salim / +968 9123 4567',
        'B': 'Seeb',
        'C': 'Salalah',
        'D': 'Dalli'
      }),
      ExcelRow(3, {'A': 'ليلى\n٠٠٩٦٨ ٩٢٣٤ ٥٦٧٨', 'B': 'Muscat', 'C': 'Nizwa'}),
      ExcelRow(4, {'A': 'Maha', 'B': 'Sohar', 'C': 'Muscat'}),
      ExcelRow(5, {'A': '92345678', 'B': 'Salalah', 'C': 'Sohar'}),
    ]).review();
    expect(drafts.map((r) => r['name']), ['Nora Salim', 'ليلى', 'Maha', '']);
    expect(drafts.map((r) => ImportRecipient(r, () {}).phone),
        ['91234567', '92345678', '', '92345678']);
    expect(drafts.first['carrier_name'], 'Dalli');
    expect(drafts[1]['carrier_name'], isEmpty);
  });
}
