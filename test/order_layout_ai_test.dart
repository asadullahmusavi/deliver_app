import 'package:delivery_portal/features/masar_ai/data/cloud_chat.dart';
import 'package:delivery_portal/features/masar_ai/data/order_layout_ai.dart';
import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:flutter_test/flutter_test.dart';

class _Chat implements ChatApi {
  _Chat(this.answer, {this.configured = true});
  final Object answer;
  @override
  final bool configured;
  final prompts = <String>[];

  @override
  Future<String> reply(String prompt, List<ChatTurn> history,
      {required bool arabic, bool voice = false}) async {
    expect(history, isEmpty);
    expect(prompt.length, lessThanOrEqualTo(CloudChat.maxInput));
    prompts.add(prompt);
    if (answer is ChatProblem) throw answer;
    return answer as String;
  }

  @override
  void close() {}
}

OrderSheet _table(List<List<String>> lines) => OrderSheet([
      for (final (i, values) in lines.indexed)
        ExcelRow(i + 1, {
          for (final (j, value) in values.indexed)
            if (value.isNotEmpty) String.fromCharCode(65 + j): value,
        }),
    ]);

void main() {
  test('one anonymous layout call covers a repeated 120-row merchant report',
      () async {
    OrderSheet file() => _table([
          [
            'Deliver to',
            'Phone',
            'Where to send',
            'Inside the box',
            'COD',
            'Carrier ID',
            'Service'
          ],
          for (var i = 0; i < 120; i++)
            [
              'Hassan Saleh',
              '${91000000 + i}',
              'Seeb',
              'Cardamom',
              '9.5',
              '34',
              'vip'
            ],
        ]);
    final api = _Chat(
        '```json\n{"A":"name","C":"address","D":"contents","E":"name of my choice","F":"carrier_id","G":"service"}\n```');
    final ai = OrderLayoutAI(api);
    final matched = await ai.detect(file());
    expect(ai.applied, isTrue);
    expect(matched.orders(), hasLength(120));
    expect(matched.orders().last.phone, '+96891000119');
    expect(matched.orders().last.name, 'Hassan Saleh');
    expect(matched.orders().first.contents, 'Cardamom');
    expect(matched.orders().first.codAmount, '9.500');
    expect(matched.orders().first.carrierId, isNull);
    await ai.detect(file());
    expect(api.prompts, hasLength(1));
    expect(api.prompts.single, contains('inside the box'));
    for (final raw in [
      'Hassan',
      'Saleh',
      '91000000',
      'Seeb',
      'Cardamom',
      '9.5',
      '34',
      'vip'
    ]) {
      expect(
          api.prompts.single.toLowerCase(), isNot(contains(raw.toLowerCase())));
    }
  });

  test('an unfamiliar multilingual heading needs a phone column below it',
      () async {
    final input = _table([
      ['Nom du destinataire', 'Téléphone', 'Adresse de livraison', 'Contenu'],
      ['مريم', '٩١٢٣٤٥٦٧', 'صحار', 'عطر'],
      ['جلال', '92345678', 'نزوى', 'شاي'],
    ]);
    expect(input.header, -1);
    final api = _Chat('{"A":"name","B":"phone","C":"address","D":"contents"}');
    final result = await OrderLayoutAI(api).detect(input);
    expect(result.header, 0);
    expect(result.orders(), hasLength(2));
    expect(result.orders().first.phone, '+96891234567');
    expect(result.orders().first.name, 'مريم');
    expect(api.prompts.single, contains('phone-like'));
    expect(api.prompts.single, isNot(contains('مريم')));
  });

  test('headerless input never loses its first order or sends a sample',
      () async {
    final input = _table([
      ['Sarah', '91234567', 'Nizwa', 'Roses'],
      ['Waleed', '92345678', 'Muscat', 'Coffee'],
    ]);
    final api =
        _Chat('{"A":"name","B":"contents","C":"address","D":"contents"}');
    final result = await OrderLayoutAI(api).detect(input);
    expect(result.header, -1);
    expect(result.mapping['B'], 'phone');
    expect(result.data, hasLength(2));
    expect(result.review().first['name'], 'Sarah');
    expect(result.review().first['contents'], 'Roses');
    for (final raw in input.rows.expand((r) => r.cells.values)) {
      expect(api.prompts.single, isNot(contains(raw)));
    }
  });

  test('AI cannot guess between unnamed local and international contacts',
      () async {
    final input = _table([
      ['From', 'To', 'Receiver', '', '', 'Inside the box'],
      ['Seeb', 'Sohar', 'Aisha', '96612340000', '91234567', 'Books'],
      ['Nizwa', 'Seeb', 'Amira', '96612340001', '92223333', 'Soap'],
    ]);
    final api = _Chat('{"D":"phone","F":"contents"}');
    final result = await OrderLayoutAI(api).detect(input);
    expect(result.mapping.containsValue('phone'), isFalse);
    expect(result.review().first.extra['D'], '96612340000');
    expect(result.review().first.extra['E'], '91234567');
    expect(result.review().first.description, 'Books');
    expect(api.prompts.single, isNot(contains('phone-like')));
  });

  test('ambiguous replies cannot change billing, contact, rates or service',
      () async {
    final input = _table([
      [
        'Name',
        'Phone',
        'Address',
        'Inside the box',
        'Order total',
        'Callback',
        'Contact person',
        'Deliver to',
        'Huda Ali',
        'Sender ID',
        '<inject>123'
      ],
      [
        'Safeera',
        '91234567',
        'Seeb',
        'Glasses',
        '99.50',
        '99887766',
        'A',
        'B',
        'C',
        'D',
        'E'
      ],
    ]);
    final api = _Chat(
        '{"A":"city","B":"name","C":"area","D":"cod_omr","E":"carrier_id","F":"service","G":"first_name","H":"first_name","I":"last_name","J":"address2","K":"governorate","X":"phone"}');
    final before = Map.of(input.mapping);
    final result = await OrderLayoutAI(api).detect(input);
    expect(result.mapping, before);
    expect(api.prompts.single, isNot(contains('Huda')));
    expect(api.prompts.single, isNot(contains('inject')));
    expect(api.prompts.single, isNot(contains('99887766')));
    expect(api.prompts.single, isNot(contains('99.50')));
  });

  test('Arabic headings can complete missing fields without replacing a name',
      () async {
    final input = _table([
      ['الاسم', 'رقم الجوال', 'وجهة الطرد', 'محتوى الصندوق', 'الشخص المستفيد'],
      ['مالك', '٩١٢٣٤٥٦٧', 'مسقط', 'قهوة', 'مصطفى'],
    ]);
    final api =
        _Chat('{"A":"city","C":"address","D":"contents","E":"first_name"}');
    final result = await OrderLayoutAI(api).detect(input);
    expect(result.orders().first.name, 'مالك');
    expect(result.orders().first.address, 'مسقط');
    expect(result.orders().first.contents, 'قهوة');
    expect(api.prompts.single, contains('محتوى الصندوق'));
    expect(api.prompts.single, isNot(contains('مالك')));
    expect(api.prompts.single, isNot(contains('٩١٢٣٤٥٦٧')));
    expect(api.prompts.single, isNot(contains('قهوة')));
  });

  test('a disabled or failed assistant leaves local detection available',
      () async {
    for (final api in [
      _Chat('', configured: false),
      _Chat(ChatProblem.quota),
      _Chat('invalid'),
      _Chat('[{"A":"name"}]')
    ]) {
      final input = _table([
        ['Deliver to', 'Phone'],
        ['Sana', '91234567']
      ]);
      final ai = OrderLayoutAI(api);
      final result = await ai.detect(input);
      await ai.detect(input);
      expect(ai.unavailable, isTrue);
      expect(ai.applied, isFalse);
      expect(result.mapping, {'B': 'phone'});
      expect(result.review().first.extra['A'], 'Sana');
      expect(api.prompts, hasLength(api.configured ? 1 : 0));
    }
  });

  test('compact merchant file keeps supplied text and gaps on the same order',
      () async {
    final ai = OrderLayoutAI(_Chat('', configured: false));
    final result = await ai.detect(_table([
      ['parchel name', 'from', 'to', 'company'],
      ['protien', 'salalah', 'sohor', 'dalli'],
      ['perfum', 'muscut', 'nizwha', ''],
      ['icemaker', 'salalah', 'nizwha', 'mshwaar'],
    ]));
    expect(result.mapping, {
      'A': 'contents',
      'B': 'pickup_address',
      'C': 'address',
    });
    expect(ai.unavailable, isFalse);
    final rows = result.review();
    expect(rows.map((r) => r.row), [2, 3, 4]);
    expect(rows.map((r) => r.description), ['protien', 'perfum', 'icemaker']);
    expect(
        rows.map((r) => r['pickup_address']), ['salalah', 'muscut', 'salalah']);
    expect(rows.map((r) => r.deliveryAddress), ['sohor', 'nizwha', 'nizwha']);
    expect(rows.map((r) => r['carrier_name']), everyElement(isEmpty));
    for (final row in rows) {
      expect(row['name'], isEmpty);
      expect(row['phone'], isEmpty);
      expect(row['service'], isEmpty);
      expect(row.extra, isEmpty);
    }
  });

  test('uses direction, column patterns and known roles for unfamiliar labels',
      () async {
    final api = _Chat(
        '{"A":"carrier_name","B":"address","C":"pickup_address","D":"contents","E":"name","F":"pickup_phone","G":"phone","H":"carrier_id"}');
    final sheet = _table([
      [
        'Which courier handles this?',
        'Where is it going?',
        'Where should we collect from?',
        'What is packed in the box?',
        'Who gets this parcel?',
        'Contact at origin',
        'Mobile',
        'Order total'
      ],
      [
        'ProviderX',
        'Sohar',
        'Salalah',
        'Coffee',
        'Ali',
        '92222222',
        '93333333',
        '17.90'
      ],
    ]);
    final result = await OrderLayoutAI(api).detect(sheet);
    final row = result.review().single;
    expect(row['name'], 'Ali');
    expect(row['phone'], '93333333');
    expect(row['contents'], 'Coffee');
    expect(row['pickup_phone'], '92222222');
    expect(row['pickup_address'], 'Salalah');
    expect(row['address'], 'Sohar');
    expect(row['carrier_name'], isEmpty);
    expect(row.extra.containsKey('A'), isFalse);
    expect(api.prompts.single, isNot(contains('carrier_name')));
    expect(row['cod_omr'], isEmpty);
    expect(row['carrier_id'], isEmpty);
    expect(row.extra['H'], '17.90');
    expect(api.prompts.single, contains('G=phone'));
    expect(api.prompts.single, contains('locality'));
    for (final value in sheet.rows.last.cells.values) {
      expect(api.prompts.single, isNot(contains(value)));
    }
  });

  test('unknown route labels can form a header without recipient contacts',
      () async {
    final api = _Chat(
        '{"A":"contents","B":"pickup_address","C":"address","D":"carrier_name"}');
    final sheet = _table([
      ['Inside the box', 'Where to pick up', 'Where to send', 'Chosen courier'],
      ['Tea', 'Nizwa', 'Sohar', 'Swift'],
      ['Flowers', 'Seeb', 'Muscat', ''],
    ]);
    expect(sheet.header, -1);
    final result = await OrderLayoutAI(api).detect(sheet);
    expect(result.header, 0);
    expect(result.review().last['address'], 'Muscat');
    expect(result.review().last['carrier_name'], '');
    expect(result.review().first['pickup_address'], 'Nizwa');
    expect(result.review().first['carrier_name'], isEmpty);
  });

  test('a model cannot swap the two contacts or replace a carrier with a name',
      () async {
    final api = _Chat(
        '{"B":"address","C":"pickup_address","D":"name","E":"phone","F":"pickup_phone"}');
    final result = await OrderLayoutAI(api).detect(_table([
      [
        'Product',
        'Collection from',
        'Recipient town',
        'Preferred courier',
        'Contact at origin',
        'How to reach recipient'
      ],
      ['Tea', 'Nizwa', 'Salalah', 'CourierX', '95555555', '97777777']
    ]));
    expect(
        result.mapping, {'A': 'contents', 'E': 'pickup_phone', 'F': 'phone'});
    final row = result.review().single;
    expect(row['phone'], '97777777');
    expect(row['pickup_phone'], '95555555');
    expect(row.extra, {'B': 'Nizwa', 'C': 'Salalah'});
    expect(row['carrier_name'], isEmpty);
  });

  test('Arabic, shuffled columns and blank cells require no template', () {
    final rows = _table([
      ['شركة', 'إلى', 'اسم الطرد', 'من', 'اسم المستلم', 'هاتف', 'طريقة الشحن'],
      ['دالي', 'صحار', 'شاي', 'صلالة', 'فاطمة', '٩١٢٣٤٥٦٧', 'VIP'],
      ['', 'نزوى', '', 'مسقط', 'علي', '', ''],
    ]).review();
    expect(rows.first['carrier_name'], 'دالي');
    expect(rows.first['pickup_address'], 'صلالة');
    expect(rows.first['address'], 'صحار');
    expect(rows.first['service'], 'VIP');
    expect(rows.first['phone'], '٩١٢٣٤٥٦٧');
    expect(rows.first['contents'], 'شاي');
    expect(rows.last['name'], 'علي');
    for (final key in ['phone', 'carrier_name', 'contents', 'service']) {
      expect(rows.last[key], isEmpty);
    }
  });

  test('specific carrier wins and from/to use phone evidence where applicable',
      () {
    final row = _table([
      ['Company', 'Shipping company', 'From', 'To', 'Delivery method'],
      ['Retail shop', 'Dalli', '99123456', '93111111', 'Branch'],
    ]).review().single;
    expect(row['carrier_name'], 'Dalli');
    expect(row.extra['A'], 'Retail shop');
    expect(row['pickup_phone'], '99123456');
    expect(row['phone'], '93111111');
    expect(row['service'], isEmpty);
    expect(row.extra['E'], 'Branch');
  });
}
