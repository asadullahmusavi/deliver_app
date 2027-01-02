import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/data/order_layouts.dart';
import 'package:flutter_test/flutter_test.dart';

List<ExcelRow> _matrix(List<List<String>> rows) => [
      for (final (i, row) in rows.indexed)
        ExcelRow(i + 1, {
          for (final (j, cell) in row.indexed)
            if (cell.isNotEmpty) String.fromCharCode(65 + j): cell,
        }),
    ];

void main() {
  test('transposed orders retain sparse fields, original text and extras', () {
    final input = _matrix([
      ['Dispatch sheet'],
      ['Order ID', 'J-1', 'J-2', 'J-3'],
      ['Parcel name', 'Coffee', 'Book', 'Dates'],
      ['From', 'Muscat', 'Nizwa', 'Seeb'],
      ['To', 'Sohar', 'Muscat', 'Nizwa'],
      ['Company', 'Dalli', '', 'Mshwaar'],
      ['Phone', '', '91234567', ''],
    ]);
    final drafts = OrderSheet(input).review();
    expect(drafts.map((r) => r.row).toSet(), hasLength(3));
    expect(drafts.map((r) => r['contents']), ['Coffee', 'Book', 'Dates']);
    expect(drafts.map((r) => r['pickup_address']), ['Muscat', 'Nizwa', 'Seeb']);
    expect(drafts.map((r) => r['address']), ['Sohar', 'Muscat', 'Nizwa']);
    expect(drafts.map((r) => r['carrier_name']), ['Dalli', '', 'Mshwaar']);
    expect(drafts.map((r) => r['phone']), ['', '91234567', '']);
    expect(drafts[1].extra.values, contains('J-2'));
  });

  test('stacked forms handle missing and reordered keys independently', () {
    final drafts = OrderSheet(_matrix([
      ['Recipient', 'Aisha'],
      ['Address', 'Seeb'],
      ['Product', 'Sweets'],
      ['Company', 'Dalli'],
      ['Recipient', 'Ali'],
      ['Product', 'Roses'],
      ['Phone', '91234567'],
      ['Address', 'Nizwa'],
    ])).review();
    expect(drafts.map((r) => r['name']), ['Aisha', 'Ali']);
    expect(drafts.map((r) => r['address']), ['Seeb', 'Nizwa']);
    expect(drafts.map((r) => r['phone']), ['', '91234567']);
    expect(drafts.map((r) => r['carrier_name']), ['Dalli', '']);
    expect(drafts.map((r) => r['contents']), ['Sweets', 'Roses']);
  });

  test('two-level headings separate sender, recipient and parcel names', () {
    final row = OrderSheet(_matrix([
      ['Sender', '', '', 'Recipient', '', '', 'Parcel', 'Delivery company'],
      ['Name', 'Phone', 'City', 'Name', 'Phone', 'Area', 'Name'],
      [
        'Seller',
        '92345678',
        'Seeb',
        'Mariam',
        '91234567',
        'Al Hail',
        'Cards',
        'Dalli'
      ],
    ])).review().single;
    expect(row['pickup_name'], 'Seller');
    expect(row['pickup_phone'], '92345678');
    expect(row['pickup_address'], 'Seeb');
    expect(row['name'], 'Mariam');
    expect(row['phone'], '91234567');
    expect(row['address'], 'Al Hail');
    expect(row['contents'], 'Cards');
    expect(row['carrier_name'], 'Dalli');
  });

  test('Arabic grouped headings and repeated page labels preserve row numbers',
      () {
    final row = OrderSheet(_matrix([
      ['المستلم', '', 'المرسل', ''],
      ['الاسم', 'الهاتف', 'الاسم', 'الهاتف'],
      ['ليلى', '91234567', 'أحمد', '93214567'],
    ])).review().single;
    expect(row['pickup_name'], 'أحمد');
    expect(row['name'], 'ليلى');
    expect(row['phone'], '91234567');
    expect(row.row, 3);
    final sheet = OrderSheet(_matrix([
      ['Name', 'Phone', 'Product'],
      ['Mariam', '91234567', 'Tea'],
      ['Name', 'Phone', 'Product'],
      ['Mariam', '91234567', 'Tea'],
    ]));
    expect(sheet.data.map((r) => r.number), [2, 4]);
  });

  test('ambiguous blocks and real rows resembling a label are not discarded',
      () {
    for (final input in [
      _matrix([
        ['Name', 'Salim'],
        ['Phone', '91234567']
      ]),
      _matrix([
        ['Recipient', 'A'],
        ['Phone', '91234567'],
        ['Product', 'Cards'],
        ['Recipient', 'B']
      ]),
      _matrix([
        ['From', 'To', 'Company'],
        ['Seeb', 'Sohar', 'Dalli'],
        ['Sohar', 'Seeb', 'Dalli']
      ]),
      _matrix([
        ['Name', 'Phone', 'Product'],
        ['Name', '91234567', 'Book'],
        ['Name', '91234567', 'Book']
      ]),
    ]) {
      expect(normalizeOrderLayout(input), same(input));
    }
  });

  test('labelled order cards use their own keys even in different orders', () {
    final records = OrderSheet(_matrix([
      ['Parcel: Wallet\nFrom: Sohar\nTo: House 6, Seeb\nCompany: Dalli'],
      ['To: Nizwa\nItem: Oud\nPhone: 93214567\nFrom: Muscat'],
    ])).review();
    expect(records.map((r) => r['address']), ['House 6, Seeb', 'Nizwa']);
    expect(records.map((r) => r['carrier_name']), ['Dalli', '']);
    expect(records.map((r) => r['phone']), ['', '93214567']);
    expect(records.map((r) => r['contents']), ['Wallet', 'Oud']);
    final stacked = OrderSheet(_matrix([
      ['المنتج: كوب'],
      ['من: صلالة'],
      ['إلى: صحار']
    ]));
    expect(stacked.review().single['pickup_address'], 'صلالة');
    expect(stacked.review().single['address'], 'صحار');
  });

  test('explicit carrier after grouped recipient heading stays a carrier', () {
    final row = OrderSheet(_matrix([
      ['Sender', '', 'Recipient', '', ''],
      ['Name', 'Phone', 'Name', 'Phone', 'Delivery company'],
      ['Shop', '92887766', 'Amal', '99113344', 'Dalli']
    ])).review().single;
    expect(row['carrier_name'], 'Dalli');
    expect(row['phone'], '99113344');
    expect(row['pickup_phone'], '92887766');
  });
}
