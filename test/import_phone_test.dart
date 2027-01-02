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
      'Mobile No. = +968 9123 4567',
      'Recipient phone： ٩١٢٣ ٤٥٦٧',
      'رقم الهاتف المستلم ٩١٢٣٤٥٦٧',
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
      'P H O N E',
      'Phone (Oman)',
      'Mobile Num',
      'Phone number of Receiver',
      'Customer Tel No.',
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
  test('number first and labelled combined contacts preserve each row', () {
    final rows = OrderSheet(const [
      ExcelRow(1, {'A': 'Name / Phone', 'B': 'To', 'C': 'From'}),
      ExcelRow(2, {
        'A': 'Huda Said | Mobile: +968 9123 4567',
        'B': 'Seeb',
        'C': 'Sohar'
      }),
      ExcelRow(3, {'A': '٩٢٣٤ ٥٦٧٨ — نور علي', 'B': 'Seeb', 'C': 'Sohar'}),
      ExcelRow(4, {'A': 'Sender / 97555555', 'B': 'Seeb', 'C': 'Sohar'}),
      ExcelRow(5, {'A': 'Invoice 93456789', 'B': 'Seeb', 'C': 'Sohar'}),
    ]).review();
    expect(rows.take(2).map((r) => r['name']), ['Huda Said', 'نور علي']);
    expect(rows.map((r) => ImportRecipient(r, () {}).phone),
        ['91234567', '92345678', '', '']);
  });

  test('only labelled recipient phones can fill a missing number from a note',
      () {
    const note = 'Azaiba, Villa 23\nWhatsApp: +968 9123 4567';
    final row = _row('Address line 2', note);
    expect(row['address'], contains(note));
    expect(row.requireOrder().phone, '+96891234567');
    expect(
        _row('Delivery instructions', 'مسقط، رقم الهاتف: ٩١٢٣٤٥٦٧')
            .requireOrder()
            .phone,
        '+96891234567');
    for (final text in [
      'Invoice: 91234567',
      'Driver | Phone: 91234567',
      'Oman; Tel: +971 91234567',
      'House 91234567',
      'الشركة، هاتف: ٩١٢٣٤٥٦٧',
      'Phone: 91234567 | Mobile: 92222222',
      'Phone: 91234567 | 92222222',
    ]) {
      expect(_row('Description', text)['phone'], isEmpty, reason: text);
    }
    final labeled = OrderSheet(const [
      ExcelRow(1, {'A': 'Phone', 'B': 'To'}),
      ExcelRow(2, {'A': '+971 91234567', 'B': note}),
    ]).review().single;
    expect(labeled['phone'], '+971 91234567');
  });

  test('empty markers do not hide a phone in the same recipient details', () {
    final rows = OrderSheet(const [
      ExcelRow(1, {'A': 'Phone', 'B': 'Mobile', 'C': 'Address'}),
      ExcelRow(2, {'A': 'N/A', 'B': '91234567', 'C': 'Sohar'}),
      ExcelRow(3, {'A': '-', 'C': 'Sohar, Mobile: 92345678'}),
      ExcelRow(4, {'A': '—', 'C': 'Sohar'}),
    ]).review();
    expect(rows.map((r) => ImportRecipient(r, () {}).phone),
        ['91234567', '92345678', '']);
    expect(rows.last.problems, contains('phone'));
  });

  test('blank phone headings accept one unambiguous contact column', () {
    final rows = OrderSheet(const [
      ExcelRow(1, {'A': 'To', 'B': 'From'}),
      ExcelRow(2, {'A': 'Nizwa', 'B': 'Sohar', 'C': '91111111 | Huda'}),
      ExcelRow(3, {'A': 'Seeb', 'B': 'Muscat', 'C': '92345678'}),
    ]).review();
    expect(rows.first['name'], 'Huda');
    expect(rows.map((r) => r['phone']), ['91111111', '92345678']);
    for (final numbers in [
      {'C': '12345678'},
      {'C': '91111111', 'D': '72222222'},
    ]) {
      final draft = OrderSheet([
        const ExcelRow(1, {'A': 'To', 'B': 'From'}),
        ExcelRow(2, {'A': 'Nizwa', 'B': 'Sohar', ...numbers}),
      ]).review().single;
      expect(draft['phone'], isEmpty);
    }
  });

  test('mixed Excel contacts stay on their rows and need valid Oman numbers',
      () {
    for (final title in ['', 'Number', 'Contact']) {
      final rows = OrderSheet([
        ExcelRow(1, {
          'A': 'From',
          'B': 'To',
          'C': 'Receiver',
          if (title.isNotEmpty) 'D': title,
          'E': 'Sender Phone'
        }),
        const ExcelRow(
            2, {'A': 'Seeb', 'B': 'Nizwa', 'C': 'Salim', 'E': '97777777'}),
        const ExcelRow(
            3, {'A': 'Seeb', 'B': 'Sohar', 'C': 'Huda', 'D': '966-9123-4000'}),
        const ExcelRow(
            4, {'A': 'Seeb', 'B': 'Nizwa', 'C': 'Sara', 'D': '+968 9123 4567'}),
        const ExcelRow(
            5, {'A': 'Seeb', 'B': 'Nizwa', 'C': 'Noor', 'D': '٠٠٩٦٦٩١٢٣٤٠٠١'}),
        const ExcelRow(
            6, {'A': 'Seeb', 'B': 'Sohar', 'C': 'Ali', 'D': '91230002'}),
      ]).review();
      expect(rows.map((r) => ImportRecipient(r, () {}).phone),
          ['', '966-9123-4000', '91234567', '٠٠٩٦٦٩١٢٣٤٠٠١', '91230002'],
          reason: title);
      expect(rows.map((r) => r.problems.containsKey('phone')),
          [true, true, false, true, false]);
      expect(rows.first.pickupPhone, '97777777');
      rows[1].edit({'phone': '91112222'});
      rows[1].readValues();
      expect(rows[1]['phone'], '91112222');
    }
  });

  test('foreign-looking references need a delivery context and a safe column',
      () {
    for (final title in [
      'Invoice',
      'Tracking',
      'Order ID',
      'COD',
      'Driver phone',
      'Sender phone'
    ]) {
      expect(_row(title, '96691234000')['phone'], isEmpty, reason: title);
    }
    final row = OrderSheet(const [
      ExcelRow(1, {'A': 'Name', 'B': 'Contents'}),
      ExcelRow(2, {'A': 'Huda', 'B': 'Book', 'C': '96691234000'}),
    ]).review().single;
    expect(row['phone'], isEmpty);
    expect(row.extra['C'], '96691234000');
  });

  test('a missing marker does not hide other contact values', () {
    final rows = OrderSheet(const [
      ExcelRow(1, {'A': 'Contact', 'B': 'To'}),
      ExcelRow(2, {'A': '-', 'B': 'Nizwa'}),
      ExcelRow(3, {'A': '91919191', 'B': 'Seeb'}),
    ]).review();
    expect(rows.first.problems, contains('phone'));
    expect(rows.last['phone'], '91919191');
  });
}
