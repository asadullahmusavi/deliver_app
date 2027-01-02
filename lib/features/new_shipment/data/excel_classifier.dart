/// Predicts a shipment field from a heading only. No order data is needed.
/// Each heading is an independent example; an uncertain match stays unassigned.
String? predictExcelField(String label) {
  if (label.length > 120 || _unsafeUnits.hasMatch(label)) return null;
  final field = _classifier.predict(_normalize(label));
  if (field != null) return field;

  // Bilingual exports often put "اسم المستلم / Recipient name" on one line.
  // Never select just one half of a conflicting or unknown pair.
  final parts = label.split(_separator);
  if (parts.length != 2) return null;
  final left = _classifier.predict(_normalize(parts.first));
  return left != null && left == _classifier.predict(_normalize(parts.last))
      ? left
      : null;
}

final _unsafeUnits = RegExp(r'[\p{Sc}%٪]', unicode: true);
final _separator = RegExp(
    r'\s*(?:[/|\n(\[–—]|\s-\s)\s*|(?<=[a-zA-Z])\s+(?=[ء-ي])|(?<=[ء-ي])\s+(?=[a-zA-Z])');
final _classifier = _HeaderClassifier();

String _normalize(String value) => value
    .replaceAllMapped(RegExp(r'([A-Z])([A-Z][a-z])'), (m) => '${m[1]} ${m[2]}')
    .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
    .toLowerCase()
    .replaceAll(RegExp(r"['’]s\b"), '')
    .replaceAll(RegExp(r'[\u0640\u064b-\u065f\u0670\u200c-\u200f\ufeff]'), '')
    .replaceAll(RegExp('[أآإٱ]'), 'ا')
    .replaceAll(RegExp('[ىيی]'), 'ي')
    .replaceAll('ک', 'ك')
    .replaceAll('ة', 'ه')
    .replaceAllMapped(
        RegExp('[٠-٩۰-۹]'), (m) => (m[0]!.codeUnitAt(0) & 15).toString())
    .replaceAllMapped(RegExp(r'([a-zء-ي])([0-9])'), (m) => '${m[1]} ${m[2]}')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

const _examples = {
  'name': 'to name|to contact name|deliver to name|name of recipient|'
      'name|full name|recipient|recipient name|recipient full name|'
      'receiver|receiver name|receiver full name|consignee|consignee name|'
      'customer|customer name|customer full name|buyer name|client name|'
      'contact name|ship to name|shipping name|shipping full name|delivery name|'
      'recipient contact name|receiver contact name|consignee full name|'
      'delivery contact name|client full name|customer contact name|'
      'shipping address name|ship to full name|fullname|customername|'
      'اسم|الاسم|الاسم الكامل|المستلم|اسم المستلم|اسم المستلم بالكامل|'
      'اسم المستلم الكامل|اسم المستفيد|اسم المستلم الثلاثي|اسم المستلم للشحنة|المرسل إليه|'
      'اسم العميل بالكامل|اسم الزبون الكامل|اسم الشخص المستلم|الزبون|'
      'العميل|اسم العميل|اسم العميل الكامل|اسم الزبون|اسم المشتري|اسم المرسل إليه',
  'first_name': 'first name|given name|customer first name|shipping first name|'
      'recipient first name|receiver first name|shipping address first name|'
      'firstname|الاسم الأول|اسم العميل الأول|الاسم الأول للمستلم',
  'last_name': 'last name|surname|family name|customer last name|'
      'shipping last name|recipient last name|receiver last name|'
      'shipping address last name|lastname|اسم العائلة|اللقب|الاسم الأخير|'
      'اسم عائلة المستلم|اسم العائلة للمستلم|اسم عائلة العميل',
  'phone': 'to phone|to mobile|to phone number|drop off phone|'
      'p h o n e|m o b i l e|t e l|g s m|phone oman|mobile oman|'
      'phone required|mobile required|primary phone number|primary mobile number|'
      'customer phone num|receiver phone num|recipient phone num|mobile num|mob num|'
      'phone number of recipient|phone number of receiver|phone number of customer|'
      'customer tel no|recipient tel no|mobile no oman|phone number oman|'
      'phn|phn no|phn number|phone no 968|cell no|contact tel|contact mobile number|'
      'mobile phone no|gsm number 968|phone num|phone nbr|phone numbr|phone n|'
      'receiver contact no|customer contact no|recipient contact no|consignee contact number|'
      'customer cell|recipient cell|cellular|cellular phone|cellphone number|'
      'ph|ph no|p h no|ph number|mob|mob no|mob number|tel no|tel number|telephone no|'
      'telephone number|mobile phone|mobile phone number|cell phone number|mobile tel|'
      'tel 968|gsm 968|whatsapp 968|whatsapp no 968|whatsapp number 968|contact no 968|'
      'whats app no|whats app 968|whats app no 968|whats app number|whats app number 968|'
      'customer whats app|recipient whats app|phone whats app|mobile whats app|'
      'contact number 968|recipient tel|customer tel|customer gsm|recipient gsm|receiver gsm|'
      'customer phone number 968|recipient phone 968|recipient phone number 968|'
      'recipient whatsapp|customer whatsapp number|customer mobile phone|client phone number|'
      'رقم النقال للمستلم|رقم موبايل|رقم تلفون|رقم التلفون|تلفون|تليفون|رقم التليفون|'
      'رقم الاتصال|رقم الاتصال بالمستلم|رقم التواصل للمستلم|رقم تليفون المستلم|'
      'phone|mobile|gsm|tel|telephone|cell|phone number|mobile number|'
      'mobile no|phone no|contact number|contact no|contact phone|gsm no|gsm number|'
      'recipient mobile|recipient phone|recipient phone number|'
      'receiver mobile|receiver phone|receiver phone number|'
      'customer mobile|customer phone|customer phone number|customer mobile number|'
      'client phone|consignee phone|buyer phone|shipping phone|ship to phone|'
      'customer telephone|client mobile|consignee mobile|buyer mobile|'
      'shipping mobile|shipping address phone|phone no 968|mobile no 968|'
      'contact mobile|primary phone|primary mobile|cell phone|cellphone|'
      'recipient contact number|recipient mobile number|recipient phone no|'
      'receiver mobile number|receiver phone no|consignee phone number|'
      'customer contact number|customer phone no|customer mobile no|'
      'delivery phone number|delivery mobile|customer whatsapp|'
      'mobile number 968|phone number 968|phonenumber|mobilenumber|'
      'shipping phone number|delivery phone|whatsapp|whats app|whatsapp number|'
      'phone whatsapp|mobile whatsapp|phone number whatsapp|whatsapp no|'
      'phone 968|mobile 968|رقم الهاتف 968|الهاتف|هاتف|رقم الهاتف|رقم التواصل|'
      'رقم الجوال|الجوال|جوال|الموبايل|رقم الموبايل|الهاتف النقال|رقم النقال|'
      'هاتف المستلم|رقم هاتف المستلم|جوال المستلم|رقم جوال المستلم|'
      'هاتف العميل|رقم هاتف العميل|جوال العميل|رقم جوال العميل|رقم الواتساب|'
      'الهاتف المحمول|رقم الهاتف النقال|رقم الهاتف المحمول|رقم الجوال 968|'
      'رقم تواصل المستلم|رقم تواصل العميل|رقم التواصل مع المستلم|'
      'هاتف المرسل إليه|رقم هاتف المرسل إليه|رقم جوال المرسل إليه|'
      'رقم الهاتف للمستلم|رقم الهاتف للعميل|رقم موبايل المستلم|'
      'رقم موبايل العميل|رقم جوال الزبون|هاتف الزبون|رقم الواتس اب|واتس اب|'
      'واتساب|الواتساب|موبايل|رقم المحمول|رقم هاتف الزبون|رقم هاتف',
  'governorate': 'governorate|region|province|shipping province|shipping region|'
      'shipping governorate|shipping address province|shipping address governorate|'
      'shipping state|delivery governorate|destination governorate|customer governorate|'
      'المحافظة|محافظة|اسم المحافظة|محافظة التوصيل|محافظة المستلم|محافظة العميل',
  'city': 'to city|to wilayat|dropoff city|drop off city|'
      'city|town|wilayat|wilayah|wilaya|shipping city|delivery city|destination city|'
      'delivery wilayat|shipping wilayat|shipping address city|recipient city|'
      'consignee city|receiver city|ولاية المستلم|مدينة المستلم|ولاية العميل|'
      'customer city|ship to city|مدينة|المدينة|الولاية|ولاية|مدينة التوصيل|ولاية التوصيل|'
      'اسم المدينة|اسم الولاية',
  'area': 'area|district|neighborhood|neighbourhood|suburb|locality|village|'
      'shipping neighborhood|delivery district|destination area|recipient area|'
      'customer area|اسم الحي|حي|اسم القرية|قرية|منطقة المستلم|منطقة العميل|'
      'delivery area|shipping area|shipping district|المنطقة|منطقة|الحي|منطقة التوصيل|القرية|اسم المنطقة',
  'address': 'to|to address|to location|destination|drop point|drop off|dropoff|drop address|'
      'send to address|delivery point|ship to location|deliver to address|'
      'إلى|إلى أين|إلى مدينة|الوجهة|جهة التوصيل|مكان التسليم|موقع التسليم|'
      'address|address 1|address line 1|street|street address|full address|'
      'delivery address|delivery address 1|delivery location|drop off address|'
      'dropoff address|destination address|recipient address|receiver address|'
      'consignee address|customer address|customer location|shipping street|'
      'address line|address details|delivery address line 1|delivery street|'
      'recipient full address|full delivery address|customer full address|'
      'street name|way number|road number|shipping address line|location|'
      'recipient location|drop off location|destination location|الموقع|الموقع التفصيلي|موقع المستلم|'
      'عنوان المرسل إليه|عنوان المستلم الكامل|عنوان العميل بالتفصيل|عنوان التوصيل بالتفصيل|'
      'عنوان التوصيل الكامل|العنوان الأول|الشارع|اسم الشارع|رقم الشارع|رقم الطريق|'
      'shipping address|shipping address 1|shipping address line 1|ship to address|'
      'عنوان|العنوان|العنوان الكامل|العنوان بالتفصيل|العنوان التفصيلي|عنوان التوصيل|العنوان 1|'
      'عنوان التسليم|عنوان الشحن|عنوان المستلم|عنوان العميل|تفاصيل العنوان|موقع التوصيل',
  'address2': 'address 2|address line 2|shipping address 2|shipping address line 2|'
      'delivery address 2|apartment|building|building number|house number|'
      'delivery address line 2|building no|house no|villa number|flat number|'
      'apartment number|floor|landmark|nearest landmark|additional address|'
      'الطابق|رقم الشقة|رقم الفيلا|اسم المبنى|أقرب معلم|علامة مميزة|'
      'العنوان 2|العنوان الثاني|العنوان الإضافي|رقم المنزل|رقم المبنى|رقم البناية',
  'contents': 'parcel name|parchel name|parcel|parchel|name of parcel|parcel type|'
      'shipment name|name of item|name of product|name of goods|cargo name|'
      'اسم الطرد|اسم الشحنة|نوع الطرد|نوع الشحنة|الطرد|البضاعة|'
      'contents|parcel contents|shipment contents|description|shipment description|'
      'package description|product|products|product name|product description|item|'
      'items|item name|item description|lineitem name|line item name|order items|'
      'parcel description|parcel details|package contents|goods|goods description|'
      'order contents|products ordered|product title|product details|package name|'
      'product names|lineitem title|order description|shipping contents|'
      'محتويات|محتوى الطلب|محتوى الطرد|محتويات الطرد|وصف الطرد|'
      'تفاصيل المنتج|اسم البضاعة|وصف البضاعة|أسماء المنتجات|المنتج المطلوب|'
      'محتويات الشحنة|محتوى الشحنة|محتويات الطلب|الوصف|وصف الشحنة|وصف المنتج|'
      'الصنف|اسم الصنف|المنتج|اسم المنتج|المنتجات|اسم السلعة|السلعة|وصف',
};

// Never infer a collection amount, carrier, route, service or map pin from
// spelling similarity. In particular "Order total" is not necessarily COD.
const _literalOnly = {
  'pickup_name': 'from name|from contact name|ship from name|'
      'pickup name|pickup contact name|pick up contact name|'
      'sender name|sender full name|sender contact name|origin contact name|'
      'اسم المرسل|اسم المرسل بالكامل|اسم المرسل الكامل|اسم مرسل الشحنة',
  'pickup_phone': 'from phone|from mobile|from phone number|ship from phone|'
      'sender tel|sender gsm|sender whatsapp|sender whats app|pickup tel|pickup phone no|pickup mobile number|'
      'sender mobile no|sender phone no|رقم نقال المرسل|رقم تلفون المرسل|رقم الاتصال بالمرسل|'
      'pickup phone|pickup mobile|pickup phone number|pickup contact number|'
      'pick up phone|pick up contact number|pickup contact phone|sender phone|sender mobile|sender telephone|'
      'sender phone number|sender mobile number|sender contact number|origin contact phone|'
      'هاتف المرسل|جوال المرسل|رقم هاتف المرسل|رقم جوال المرسل|رقم تواصل المرسل|رقم موبايل المرسل',
  'pickup_address': 'from|from address|from city|from location|from area|from wilayat|'
      'pickup|pick up|collection point|collection location|collect from|collection city|'
      'pickup city|pickup area|pickup wilayat|pickup point|pick up city|origin|origin city|'
      'origin location|ship from|ship from address|sender city|dispatch address|'
      'من|من أين|من مدينة|نقطة الانطلاق|مدينة المرسل|مكان الاستلام|موقع الاستلام|عنوان الاستلام|'
      'pickup address|pick up address|pickup location|pick up location|'
      'sender address|sender location|origin address|collection address|pickup point address|'
      'عنوان المرسل|موقع المرسل|عنوان الاستلام من المرسل|عنوان استلام الشحنة من المرسل|'
      'موقع استلام الشحنة من المرسل|عنوان استلام الشحنة|موقع استلام الشحنة',
  'quantity': 'quantity|qty|item qty|item quantity|product qty|product quantity|'
      'lineitem quantity|line item quantity|quantity ordered|units ordered|'
      'الكمية|كمية|كمية المنتج|كمية الصنف|عدد القطع|عدد الوحدات|الكمية المطلوبة',
  'delivery_notes': 'delivery instructions|delivery notes|delivery note|'
      'drop off instructions|shipping instructions|driver notes|instructions for driver|'
      'تعليمات التوصيل|ملاحظات التوصيل|ملاحظات للتوصيل|ملاحظات للسائق|'
      'تعليمات للمندوب|ملاحظات للمندوب|تعليمات التسليم',
  'coordinates': 'coordinates|gps|gps coordinates|lat lng|lat lon|lat long|'
      'latitude longitude|delivery coordinates|location coordinates|destination coordinates|'
      'map link|maps link|map url|gps link|location link|google maps|google map|'
      'google maps link|google map link|google maps url|delivery location link|'
      'الإحداثيات|إحداثيات|إحداثيات الموقع|إحداثيات التوصيل|خط العرض وخط الطول|'
      'رابط الخريطة|رابط الموقع|رابط موقع التوصيل|موقع خرائط جوجل|رابط خرائط جوجل',
  'latitude':
      'latitude|lat|gps latitude|delivery latitude|destination latitude|خط العرض',
  'longitude':
      'longitude|lng|lon|long|gps longitude|delivery longitude|destination longitude|خط الطول',
  'cod_omr': 'cod|c o d|cod omr|c o d omr|cod amount|cod amount omr|cod value omr|'
      'cash on delivery|cash on delivery cod|cash on delivery omr|cash on delivery amount|'
      'cash on delivery amount omr|amount to collect omr|'
      'مبلغ التحصيل|مبلغ التحصيل بالريال العماني|مبلغ التحصيل ر ع|مبلغ التحصيل omr|cod ر ع|'
      'قيمة التحصيل|مبلغ التحصيل عند التسليم|مبلغ الدفع عند الاستلام',
  'service': 'service|service type|delivery service|delivery service type|'
      'shipping service|نوع الخدمة|خدمة التوصيل',
  'carrier_name': 'company|company name|delivery co|courier company|logistics company|'
      'compnay|compny|comapny|company namea|companyname|companys|company names|'
      'delivery compnay|delivery compny|delivery compay|delivery comapny|'
      'courier co|delivery co name|delivery agency|courier service name|'
      'company for delivery|delivery company service provider|shipping company name|'
      'delivery provider name|courier company name|logistics partner|delivery carrier|'
      'delivery courier|courier service provider|company of delivery|transporter|'
      'delivered by|shipped by|courier partner|courier provider|shipping co|'
      'شركه التوصيل|جهة التوصيل المختارة|الشركة الناقلة|الشركة الموصلة|'
      'شركة توصيل|شركة الشحن والتوصيل|اسم شركة النقل|شركة الشحن المختارة|'
      'delivery provider|shipping provider|shipping partner|delivery firm|shipping agent|'
      'الشركة|شركة|اسم الشركة|الناقل|شركة النقل|شركة التوصيل المختارة|'
      'carrier|carrier name|courier|courier name|delivery company|'
      'delivery company name|delivery partner|shipping carrier|shipping company|'
      'شركة التوصيل|شركة الشحن|اسم شركة التوصيل|اسم شركة الشحن|اسم الناقل',
  'carrier_id': 'carrier id|delivery company id|courier id|'
      'رقم شركة التوصيل|معرف شركة التوصيل|معرف شركة الشحن',
  'branch_id': 'branch id|pickup branch id|رقم الفرع|معرف الفرع',
};

/// A nearest-neighbour model over word and character features. The index
/// keeps the number of comparisons bounded on large spreadsheets.
class _HeaderClassifier {
  final _exact = <String, String>{};
  final _groups = <int, List<(String, List<String>)>>{};

  _HeaderClassifier() {
    for (final entry in {..._examples, ..._literalOnly}.entries) {
      for (final sample in entry.value.split('|')) {
        final label = _normalize(sample);
        _exact[label] = entry.key;
        if (_literalOnly.containsKey(entry.key)) continue;
        final words = label.split(' ');
        (_groups[words.length] ??= []).add((entry.key, words));
      }
    }
  }

  // Keep sender, role and payment terms out of fuzzy comparisons. For example,
  // الناقل (carrier) and النقال (mobile phone) differ by a transposition.
  static const _exactOnlyTokens = {
    'الناقل',
    'العامل',
    'المستودع',
    'المرسل',
    'المتجر',
    'التاجر',
    'المندوب',
    'الموظف',
    'المورد',
    'الموزع',
    'السايق',
    'السائق',
    'البائع',
    'الموصل',
    'الشاحن',
    'للمرسل',
    'التحصيل',
    'الفاتوره',
    'company',
    'from',
    'sender',
    'billing',
    'supplier',
    'store',
    'vendor',
    'merchant',
    'shipper',
    'origin',
    'pickup',
    'courier',
    'carrier',
    'seller',
    'driver',
    'warehouse',
    'collection',
    'invoice',
    'payment',
    'cod',
    'price',
    'cost',
    'amount',
  };

  String? predict(String label) {
    if (_exact.containsKey(label)) return _exact[label];
    if (label.length < 4) return null;
    final words = label.split(' ');
    final samples = _groups[words.length];
    if (samples == null || words.any(_exactOnlyTokens.contains)) return null;
    final scores = <String, double>{};
    for (final (field, sample) in samples) {
      var sum = 0.0;
      for (var i = 0; i < words.length; i++) {
        final score = _similarity(words[i], sample[i]);
        if (score < 0.68) {
          sum = 0;
          break;
        }
        sum += score;
      }
      if (sum == 0) continue;
      final score = sum / words.length;
      if (score > (scores[field] ?? 0)) scores[field] = score;
    }
    if (scores.isEmpty) return null;
    final best = scores.entries.reduce((a, b) => a.value > b.value ? a : b);
    if (best.value < 0.74 ||
        scores.entries
            .any((s) => s.key != best.key && best.value - s.value < 0.09)) {
      return null;
    }
    return best.key;
  }

  // Dice similarity across letters and adjacent pairs tolerates missing,
  // repeated and transposed letters. Short tokens must match literally.
  double _similarity(String a, String b) {
    if (a == b) return 1;
    if (a.length < 4 || b.length < 4 || (a.length - b.length).abs() > 1) {
      return 0;
    }
    // Require a single edit per word, so sharing the long prefix of
    // an unrelated word cannot turn it into a delivery field.
    var i = 0;
    while (i < a.length && i < b.length && a[i] == b[i]) {
      i++;
    }
    if (a.length != b.length) {
      final (longer, shorter) = a.length > b.length ? (a, b) : (b, a);
      if (longer.substring(i + 1) != shorter.substring(i)) return 0;
    } else if (a.substring(i + 1) != b.substring(i + 1)) {
      if (a[i] != b[i + 1] ||
          a[i + 1] != b[i] ||
          a.substring(i + 2) != b.substring(i + 2)) {
        return 0;
      }
    }

    Set<String> features(String text) {
      final padded = '^$text\$';
      return {
        ...text.split(''),
        for (var i = 0; i < padded.length - 1; i++) padded.substring(i, i + 2),
      };
    }

    final x = features(a), y = features(b);
    final common = x.where(y.contains).length;
    return 2 * common / (x.length + y.length);
  }
}
