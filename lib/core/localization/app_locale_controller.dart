import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../storage/session_platform.dart'
    if (dart.library.js_interop) '../storage/session_platform_web.dart';

class AppLocaleController extends ChangeNotifier {
  static const _key = 'masar_ui_language';
  static const _storage = FlutterSecureStorage();
  Future<void> _saving = Future.value();

  int _request = 0;
  Locale _locale = const Locale('en');
  Map<String, String> _strings = _enFallback;

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';
  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static const Map<String, String> _enFallback = <String, String>{
    'app_name': 'Treends',
    'sub_brand': 'Masar',
    'demo_tag': 'Demo data',
    'track_shipment': 'Track your shipment',
    'track_placeholder': 'Enter tracking number',
    'track_example': 'e.g.:',
    'track_btn': 'Track',
    'track_not_found': 'No shipment found with this number.',
    'rewards_title': 'Treends Rewards',
    'rewards_next_free':
        'Only {count} shipments and your next shipment is on Treends',
    'points_suffix': 'points',
    'tab_all': 'All',
    'tab_sent': 'Sent',
    'tab_received': 'Received',
    'tab_in_progress': 'In progress',
    'paid_by_sender': 'Paid by sender',
    'incoming': 'Incoming',
    'detail_from': 'From',
    'detail_to': 'To',
    'detail_recipient': 'Recipient',
    'detail_contents': 'Contents',
    'detail_date': 'Date',
    'detail_price': 'Price',
    'cancel_shipment': 'Cancel shipment',
    'close': 'Close',
    'nav_new_shipment': 'New shipment',
    'nav_shipments': 'All shipments',
    'nav_masar_ai': 'Masar AI',
    'nav_branches': 'Branches',
    'branch_pickup': 'Branch pickup',
    'home_delivery': 'Home delivery',
    'cheapest': 'Best price',
    'fastest': 'Fastest',
    'add_order': 'Add order',
    'review_confirm': 'Confirm shipment',
    'ai_title': 'Masar AI',
    'ai_subtitle': 'Your shipping copilot',
    'ai_placeholder': 'Type a message...',
    'ai_generate_btn': 'Generate drafts',
    'search_branches': 'Search by name',
  };

  static const Map<String, String> _arFallback = <String, String>{
    'app_name': 'تريندز',
    'sub_brand': 'مسار',
    'demo_tag': 'بيانات تجريبية',
    'track_shipment': 'تتبّع شحنتك',
    'track_placeholder': 'أدخل رقم التتبع',
    'track_example': 'مثال:',
    'track_btn': 'تتبّع',
    'track_not_found': 'لم يتم العثور على شحنة بهذا الرقم.',
    'rewards_title': 'مكافآت تريندز',
    'rewards_next_free': 'باقي {count} شحنات وشحنتك القادمة على تريندز',
    'points_suffix': 'نقطة',
    'tab_all': 'الكل',
    'tab_sent': 'مرسلة',
    'tab_received': 'مستلمة',
    'tab_in_progress': 'قيد التنفيذ',
    'paid_by_sender': 'الدفع من المرسل',
    'incoming': 'واردة',
    'detail_from': 'من',
    'detail_to': 'إلى',
    'detail_recipient': 'المستلم',
    'detail_contents': 'المحتويات',
    'detail_date': 'التاريخ',
    'detail_price': 'السعر',
    'cancel_shipment': 'إلغاء الشحنة',
    'close': 'إغلاق',
    'nav_new_shipment': 'شحنة جديدة',
    'nav_shipments': 'كل الشحنات',
    'nav_masar_ai': 'مسار الذكي',
    'nav_branches': 'الفروع',
    'branch_pickup': 'استلام من الفرع',
    'home_delivery': 'توصيل للمنزل',
    'cheapest': 'أفضل سعر',
    'fastest': 'الأسرع',
    'add_order': 'إضافة طلب',
    'review_confirm': 'تأكيد الشحنة',
    'ai_title': 'مسار الذكي',
    'ai_subtitle': 'مساعدك للشحن',
    'ai_placeholder': 'اكتب رسالة...',
    'ai_generate_btn': 'إنشاء المسودات',
    'search_branches': 'بحث بالاسم',
  };

  /// The selected language belongs to this device, independently of login.
  Future<void> restore() async {
    String? saved;
    try {
      saved = useMemorySession
          ? readLanLanguage(_key)
          : await _storage.read(key: _key);
    } catch (_) {
      // Storage can be unavailable in a private browser or on a locked device.
    }
    await load(Locale(saved == 'ar' ? 'ar' : 'en'));
  }

  Future<void> load(Locale locale) async {
    final String code = locale.languageCode.toLowerCase() == 'ar' ? 'ar' : 'en';
    final request = ++_request;
    final Map<String, String> base = code == 'ar' ? _arFallback : _enFallback;
    try {
      final String raw =
          await rootBundle.loadString('assets/translations/$code.json');
      if (request != _request) return;
      _locale = Locale(code);
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _strings = <String, String>{
          ...base,
          for (final MapEntry<String, dynamic> e in decoded.entries)
            e.key: e.value.toString(),
        };
        notifyListeners();
        return;
      }
    } catch (_) {}
    if (request != _request) return;
    _locale = Locale(code);
    _strings = base;
    notifyListeners();
  }

  Future<void> toggleLanguage() => toggleLocale();

  Future<void> toggleLocale() async {
    final next = isArabic ? const Locale('en') : const Locale('ar');
    await load(next);
    if (locale != next) return;
    // Serialize rapid toggles so a slow write cannot restore an older choice.
    _saving = _saving.then((_) async {
      try {
        if (useMemorySession) {
          writeLanLanguage(_key, next.languageCode);
        } else {
          await _storage.write(key: _key, value: next.languageCode);
        }
      } catch (_) {
        // The current session still uses the selected translation.
      }
    });
    await _saving;
  }

  String tr(String key,
      {Map<String, String> params = const <String, String>{}}) {
    String out = _strings[key] ?? _enFallback[key] ?? key;
    for (final MapEntry<String, String> p in params.entries) {
      out = out.replaceAll('{${p.key}}', p.value);
    }
    return out;
  }
}
