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
    expect(matched.orders().first.carrierId, 34);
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
}
