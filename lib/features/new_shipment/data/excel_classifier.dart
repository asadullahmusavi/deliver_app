/// Predicts a shipment field from a heading only. No order data is needed.
/// Each heading is an independent example; an uncertain match stays unassigned.
String? predictExcelField(String label) {
  if (label.length > 120 || _unsafeUnits.hasMatch(label)) return null;
  final field = _classifier.predict(_normalize(label));
  if (field != null) return field;

  // Bilingual exports often put "اسم المستلم / Recipient name" on one line.
  // Never select just one half of a conflicting or unknown pair.
  final parts = label.split(RegExp(r'[/|\n]'));
  if (parts.length != 2) return null;
  final left = _classifier.predict(_normalize(parts.first));
  return left != null && left == _classifier.predict(_normalize(parts.last))
      ? left
      : null;
}

final _unsafeUnits = RegExp(r'[\p{Sc}%٪]', unicode: true);
final _classifier = _HeaderClassifier();

String _normalize(String value) => value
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
  'name': 'name|full name|recipient|recipient name|recipient full name|'
      'receiver|receiver name|receiver full name|consignee|consignee name|'
      'customer|customer name|customer full name|buyer name|client name|'
      'contact name|ship to name|shipping name|shipping full name|delivery name|'
      'اسم|الاسم|الاسم الكامل|المستلم|اسم المستلم|اسم المستلم بالكامل|'
      'العميل|اسم العميل|اسم العميل الكامل|اسم الزبون|اسم المشتري|اسم المرسل إليه',
  'first_name': 'first name|given name|customer first name|shipping first name|'
      'recipient first name|الاسم الأول|اسم العميل الأول',
  'last_name': 'last name|surname|family name|customer last name|'
      'shipping last name|recipient last name|اسم العائلة|اللقب|الاسم الأخير',
  'phone': 'phone|mobile|gsm|tel|telephone|cell|phone number|mobile number|'
      'mobile no|phone no|contact number|contact no|contact phone|gsm no|gsm number|'
      'recipient mobile|recipient phone|recipient phone number|'
      'receiver mobile|receiver phone|receiver phone number|'
      'customer mobile|customer phone|customer phone number|customer mobile number|'
      'client phone|consignee phone|buyer phone|shipping phone|ship to phone|'
      'shipping phone number|delivery phone|whatsapp|whats app|whatsapp number|'
      'phone whatsapp|mobile whatsapp|phone number whatsapp|whatsapp no|'
      'phone 968|mobile 968|رقم الهاتف 968|الهاتف|هاتف|رقم الهاتف|رقم التواصل|'
      'رقم الجوال|الجوال|جوال|الموبايل|رقم الموبايل|الهاتف النقال|رقم النقال|'
      'هاتف المستلم|رقم هاتف المستلم|جوال المستلم|رقم جوال المستلم|'
      'هاتف العميل|رقم هاتف العميل|جوال العميل|رقم جوال العميل|رقم الواتساب|'
      'واتساب|الواتساب|موبايل|رقم المحمول|رقم هاتف الزبون|رقم هاتف',
  'city': 'city|town|wilayat|wilayah|shipping city|delivery city|destination city|'
      'customer city|ship to city|مدينة|المدينة|الولاية|ولاية|مدينة التوصيل|ولاية التوصيل|'
      'اسم المدينة|اسم الولاية',
  'area': 'area|district|neighborhood|neighbourhood|suburb|locality|'
      'delivery area|shipping area|shipping district|المنطقة|منطقة|الحي|منطقة التوصيل|القرية|اسم المنطقة',
  'address': 'address|address 1|address line 1|street|street address|full address|'
      'delivery address|delivery address 1|delivery location|drop off address|'
      'dropoff address|destination address|recipient address|receiver address|'
      'consignee address|customer address|customer location|shipping street|'
      'shipping address|shipping address 1|shipping address line 1|ship to address|'
      'عنوان|العنوان|العنوان الكامل|العنوان بالتفصيل|العنوان التفصيلي|عنوان التوصيل|العنوان 1|'
      'عنوان التسليم|عنوان الشحن|عنوان المستلم|عنوان العميل|تفاصيل العنوان|موقع التوصيل',
  'address2': 'address 2|address line 2|shipping address 2|shipping address line 2|'
      'delivery address 2|apartment|building|building number|house number|'
      'العنوان 2|العنوان الثاني|العنوان الإضافي|رقم المنزل|رقم المبنى|رقم البناية',
  'contents': 'contents|parcel contents|shipment contents|description|shipment description|'
      'package description|product|products|product name|product description|item|'
      'items|item name|item description|lineitem name|line item name|order items|'
      'محتويات الشحنة|محتوى الشحنة|محتويات الطلب|الوصف|وصف الشحنة|وصف المنتج|'
      'الصنف|اسم الصنف|المنتج|اسم المنتج|المنتجات|اسم السلعة|السلعة|وصف',
};

// Never infer a collection amount, carrier, route, service or map pin from
// spelling similarity. In particular "Order total" is not necessarily COD.
const _literalOnly = {
  'latitude': 'latitude|lat|gps latitude|خط العرض',
  'longitude': 'longitude|lng|lon|long|gps longitude|خط الطول',
  'cod_omr': 'cod|c o d|cod omr|c o d omr|cod amount|cod amount omr|cod value omr|'
      'cash on delivery|cash on delivery cod|cash on delivery omr|cash on delivery amount|'
      'cash on delivery amount omr|amount to collect omr|'
      'مبلغ التحصيل|مبلغ التحصيل بالريال العماني|مبلغ التحصيل ر ع|مبلغ التحصيل omr|cod ر ع|'
      'قيمة التحصيل|مبلغ التحصيل عند التسليم|مبلغ الدفع عند الاستلام',
  'service': 'service|service type|delivery service|delivery service type|'
      'shipping service|نوع الخدمة|خدمة التوصيل',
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

  // Some unrelated Arabic terms differ by only one transposition, e.g.
  // الناقل (carrier) and النقال (mobile phone). Keep such roles unassigned.
  static const _otherRoles = {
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
    'sender',
    'billing',
    'supplier',
    'store',
    'vendor',
    'merchant',
    'shipper',
  };

  String? predict(String label) {
    if (_exact.containsKey(label)) return _exact[label];
    if (label.length < 4) return null;
    final words = label.split(' ');
    final samples = _groups[words.length];
    if (samples == null || words.any(_otherRoles.contains)) return null;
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
