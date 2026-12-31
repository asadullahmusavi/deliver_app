import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/error/app_exception.dart';
import '../../core/localization/app_locale_controller.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/theme/portal_style.dart';
import '../account/data/account_repository.dart';
import '../auth/data/account_access.dart';
import '../auth/presentation/access_dialog.dart';
import '../new_shipment/data/pickup_book.dart';
import '../new_shipment/domain/oman_place.dart';
import '../new_shipment/presentation/pickup_page.dart';
import 'reference_data.dart';

export 'reference_data.dart' show ApprovedCustomer;

const _customer = '/customer-reference';
const _merchant = '/customer-requests';

String _t(BuildContext context, String en, String ar) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

String _failure(BuildContext context, Object error) {
  final status = error is AppException ? error.statusCode : null;
  return switch (status) {
    403 => _t(
        context,
        'Check your account permissions. Only approved merchants can request details.',
        'تحقّق من صلاحيات حسابك. يمكن للتجار المعتمدين فقط طلب البيانات.',
      ),
    409 || 410 => _t(
        context,
        'This request is no longer available. Refresh the list.',
        'لم يعد هذا الطلب متاحًا. حدّث القائمة.',
      ),
    422 || 404 => _t(
        context,
        'Check the reference ID and delivery details, then try again.',
        'تحقّق من الرقم المرجعي وبيانات التوصيل ثم أعد المحاولة.',
      ),
    429 => _t(
        context,
        'Please wait a minute before trying again.',
        'يرجى الانتظار دقيقة قبل إعادة المحاولة.',
      ),
    _ => _t(
        context,
        'Could not verify the request. Refresh before trying again.',
        'تعذّر التحقق من الطلب. حدّث القائمة قبل إعادة المحاولة.',
      ),
  };
}

class CustomerReferenceScreen extends StatelessWidget {
  const CustomerReferenceScreen({
    required this.client,
    required this.loc,
    super.key,
  });

  final ApiClient client;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) =>
      _Inbox(client: client, customerLocale: loc);
}

/// Push as a route returning ApprovedCustomer. Reading a code only fills
/// the reference field. The merchant must separately send a request.
class MerchantReferenceScreen extends StatelessWidget {
  const MerchantReferenceScreen({required this.client, super.key});

  final ApiClient client;

  @override
  Widget build(BuildContext context) => _Inbox(client: client);
}

class _Inbox extends StatefulWidget {
  const _Inbox({required this.client, this.customerLocale});

  final ApiClient client;
  final AppLocaleController? customerLocale;

  @override
  State<_Inbox> createState() => _InboxState();
}

class _InboxState extends State<_Inbox> {
  final _codeInput = TextEditingController();
  String? _code, _phone, _error;
  String _name = '';
  List<ShareRequest> _requests = [];
  Timer? _poll;
  int _version = 0;
  bool _busy = false, _loading = false, _loaded = false;
  bool get _seller => widget.customerLocale == null;
  String get _endpoint => _seller ? _merchant : _customer;
  String t(String en, String ar) => _t(context, en, ar);

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(const Duration(seconds: 12), (_) {
      if (mounted &&
          ModalRoute.isCurrentOf(context) == true &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          (!_seller || _requests.isNotEmpty)) {
        _refresh(automatic: true);
      }
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _codeInput.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool automatic = false}) async {
    if (_loading || _busy) return;
    final version = _version;
    _loading = true;
    try {
      final json = await widget.client.getJson(_endpoint);
      if (!mounted || version != _version) return;
      final list = json['requests'];
      if (list is! List<dynamic>) throw const FormatException();
      final requests = list
          .map(
            (row) => ShareRequest.fromJson(
              row as Map<String, dynamic>,
              merchant: _seller,
            ),
          )
          .where((item) => item.active)
          .toList();
      if (!_seller) {
        _code = requiredText(referenceCode(requiredText(json['code'])));
        _name = json['name'] as String? ?? '';
        _phone = json['phone'] as String?;
      }
      setState(() {
        _requests = requests;
        _loaded = true;
        if (!automatic) _error = null;
      });
    } catch (error) {
      if (mounted && version == _version) {
        setState(() => _error = _failure(context, error));
      }
    } finally {
      _loading = false;
    }
  }

  Future<void> _run(Future<void> Function() task) async {
    if (_busy) return;
    _version++;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await task();
    } catch (error) {
      if (mounted) setState(() => _error = _failure(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _Scanner()),
    );
    if (!mounted || code == null) return;
    setState(() {
      _codeInput.text = code;
      _error = null;
    });
  }

  Future<void> _send() async {
    final code = referenceCode(_codeInput.text);
    if (code == null) {
      setState(
        () => _error = t(
          'Enter the eight-character reference ID.',
          'أدخل الرقم المرجعي المكوّن من ثمانية أحرف وأرقام.',
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    await _run(() async {
      final json = await widget.client.postJson(
        _merchant,
        data: {'code': code},
      );
      final entry = ShareRequest.fromJson(json, merchant: true);
      if (!entry.active || entry.label != code) throw const FormatException();
      if (!mounted) return;
      _codeInput.clear();
      setState(() {
        _requests = [entry, ..._requests.where((r) => r.id != entry.id)];
      });
    });
  }

  Future<void> _use(ShareRequest item) => _run(() async {
        final response = await widget.client.getJson('$_merchant/${item.id}');
        final customer = ApprovedCustomer.fromResponse(item, response);
        if (mounted && ModalRoute.isCurrentOf(context) == true) {
          Navigator.pop(context, customer);
        }
      });

  Future<void> _verifyPhone() async {
    var verified = false;
    await _run(() async {
      final profile = await AccountRepository(widget.client).profile();
      if (!mounted) return;
      if (profile.phoneVerified) {
        verified = true;
      } else if (profile.canVerifyPhone && profile.phone != null) {
        final result = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AccessDialog(
            widget.customerLocale!,
            AccountAccess(widget.client),
            phone: profile.phone,
          ),
        );
        verified = result == 'verified';
      } else {
        setState(
          () => _error = t(
            'Phone verification is unavailable for this account. Contact Masar support.',
            'التحقق من الهاتف غير متاح لهذا الحساب. تواصل مع دعم مسار.',
          ),
        );
      }
    });
    if (mounted && verified) await _refresh();
  }

  Future<void> _review(ShareRequest item) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _Approval(
          client: widget.client,
          loc: widget.customerLocale!,
          request: item,
          phone: _phone!,
          name: _name,
        ),
      ),
    );
    if (mounted && result == true) await _refresh();
  }

  Future<void> _decline(ShareRequest item) async {
    await _run(() async {
      await widget.client.postJson(
        '$_customer/${item.id}',
        data: {'decision': 'decline'},
      );
      if (mounted) {
        setState(() => _requests.removeWhere((r) => r.id == item.id));
      }
    });
  }

  Widget _yourCode(String code) => Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text(
                t('Your Masar reference ID', 'رقمك المرجعي في مسار'),
                style: const TextStyle(
                  color: PortalStyle.ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
              QrImageView(
                data: referencePayload(code),
                size: 206,
                backgroundColor: Colors.white,
                semanticsLabel: t('Customer QR code', 'رمز العميل'),
              ),
              TextButton.icon(
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: Text(
                  code,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 22, letterSpacing: 2),
                ),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          t('Reference copied', 'تم نسخ الرقم المرجعي'),
                        ),
                      ),
                    );
                  }
                },
              ),
              Text(
                t(
                  'Show this code to your merchant. Approve one delivery below to share your details and earn points after delivery.',
                  'أظهر الرمز للتاجر. وافق أدناه على توصيل طلب واحد لمشاركة بياناتك وكسب النقاط بعد التسليم.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(color: PortalStyle.muted),
              ),
            ],
          ),
        ),
      );

  Widget _enterCode() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t(
              'Scan the customer’s Masar QR code or enter their reference ID. They must approve before you can see delivery details.',
              'امسح رمز مسار الخاص بالعميل أو أدخل رقمه المرجعي. ستظهر بيانات التوصيل بعد موافقته.',
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _busy ? null : _scan,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(t('Scan QR code', 'مسح رمز QR')),
          ),
          const SizedBox(height: 16),
          TextField(
            enabled: !_busy,
            controller: _codeInput,
            autocorrect: false,
            enableSuggestions: false,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: t('Customer reference ID', 'الرقم المرجعي للعميل'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy || !_loaded ? null : _send,
            icon: const Icon(Icons.send_outlined),
            label: Text(t('Request permission', 'طلب الإذن')),
          ),
        ],
      );

  Widget _row(ShareRequest item) {
    final until = TimeOfDay.fromDateTime(item.expiresAt).format(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.label,
              textDirection: _seller ? TextDirection.ltr : null,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              item.approved
                  ? t('Approved until $until', 'تمت الموافقة حتى $until')
                  : t(
                      'Awaiting permission until $until',
                      'بانتظار الموافقة حتى $until',
                    ),
            ),
            if (_seller && !item.approved)
              Text(
                t(
                  'Ask your customer to open their Masar QR code page.',
                  'اطلب من العميل فتح صفحة رمز مسار الخاص به.',
                ),
              ),
            if (_seller && item.approved)
              FilledButton(
                onPressed: _busy ? null : () => _use(item),
                child: Text(t('Use for delivery', 'استخدام للتوصيل')),
              ),
            if (!_seller)
              Wrap(
                spacing: 8,
                children: [
                  if (!item.approved && _phone != null)
                    FilledButton(
                      onPressed: _busy ? null : () => _review(item),
                      child: Text(t('Review request', 'مراجعة الطلب')),
                    ),
                  TextButton(
                    onPressed: _busy ? null : () => _decline(item),
                    child: Text(
                      item.approved
                          ? t('Revoke access', 'إلغاء الإذن')
                          : t('Decline', 'رفض'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
            _seller
                ? t('Customer reference', 'مرجع العميل')
                : t('My QR code', 'رمزي الشخصي'),
          ),
          actions: [
            IconButton(
              onPressed: _busy ? null : () => _refresh(),
              tooltip: t('Refresh', 'تحديث'),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: RefreshIndicator(
                onRefresh: () => _refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_seller) _enterCode(),
                    if (_code case final code?) _yourCode(code),
                    if (_busy || (!_loaded && _error == null))
                      const LinearProgressIndicator(),
                    if (_error case final message?)
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    if (!_seller && _loaded && _phone == null)
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _verifyPhone,
                        icon: const Icon(Icons.phone_android_outlined),
                        label: Text(
                          t(
                            'Verify your phone before sharing',
                            'تحقّق من رقم هاتفك قبل مشاركة البيانات',
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Text(
                      t('Delivery requests', 'طلبات التوصيل'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (_loaded && _requests.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child:
                            Text(t('No active requests', 'لا توجد طلبات نشطة')),
                      ),
                    for (final item in _requests) _row(item),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _Approval extends StatefulWidget {
  const _Approval({
    required this.client,
    required this.loc,
    required this.request,
    required this.phone,
    required this.name,
  });

  final ApiClient client;
  final AppLocaleController loc;
  final ShareRequest request;
  final String phone, name;

  @override
  State<_Approval> createState() => _ApprovalState();
}

class _ApprovalState extends State<_Approval> {
  late final _name = TextEditingController(text: widget.name);
  final _details = TextEditingController();
  final _book = PickupBook(demo: false);
  Place? _place;
  String? _error;
  bool _busy = false;
  String t(String en, String ar) => _t(context, en, ar);

  @override
  void initState() {
    super.initState();
    _loadSavedPlaces();
  }

  Future<void> _loadSavedPlaces() async {
    try {
      final profile = await widget.client.getJson(ApiEndpoints.me);
      final id = profile['id'];
      if (mounted && id is int && id > 0) await _book.load(id);
    } on Exception {
      // Map, search and location links also work without saved places.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    _book.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final place = await Navigator.push<Place>(
      context,
      MaterialPageRoute(
        builder: (_) => PickupPage(
          loc: widget.loc,
          book: _book,
          destination: true,
          center: _place?.point ?? const LatLng(23.588, 58.383),
        ),
      ),
    );
    if (!mounted || place == null) return;
    setState(() {
      if (_place?.point != place.point) _details.clear();
      _place = place;
      _error = null;
    });
  }

  Future<void> _share() async {
    final place = _place;
    if (_busy || place == null) return;
    final name = _name.text.trim();
    final address = [
      place.name.trim(),
      if (_details.text.trim().isNotEmpty) _details.text.trim(),
    ].join(', ');
    if (name.isEmpty ||
        name.runes.length > 64 ||
        address.isEmpty ||
        address.runes.length > 255) {
      setState(
        () => _error = t(
          'Enter a name and an address of up to 255 characters.',
          'أدخل الاسم وعنوانًا لا يتجاوز 255 حرفًا.',
        ),
      );
      return;
    }
    if (!widget.request.active) {
      setState(
        () => _error = t(
          'This request expired. Ask the merchant to request access again.',
          'انتهت صلاحية الطلب. اطلب من التاجر إرسال طلب جديد.',
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await widget.client.postJson(
        '$_customer/${widget.request.id}',
        data: {
          'decision': 'approve',
          'name': name,
          'address': address,
          'latitude': place.point.latitude,
          'longitude': place.point.longitude,
        },
      );
      if (response['status'] != 'approved') throw const FormatException();
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _failure(context, error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final until =
        TimeOfDay.fromDateTime(widget.request.expiresAt).format(context);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(t('Review request', 'مراجعة الطلب'))),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.request.label,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'Only approve a merchant you recognize. They will see your name, verified phone, address and map pin for one delivery until $until. You can revoke access before booking.',
                      'وافق فقط إذا كنت تعرف التاجر. سيرى اسمك ورقم هاتفك الموثّق والعنوان والموقع على الخريطة لتوصيل طلب واحد حتى $until. يمكنك إلغاء الإذن قبل الحجز.',
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _name,
                    enabled: !_busy,
                    maxLength: 64,
                    decoration: InputDecoration(
                      labelText: t('Recipient name', 'اسم المستلم'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.verified_outlined),
                    title: Text(t('Verified phone', 'رقم الهاتف الموثّق')),
                    subtitle: Text(
                      widget.phone,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _pick,
                    icon: const Icon(Icons.location_on_outlined),
                    label: Text(
                      t('Choose delivery address', 'اختيار عنوان التوصيل'),
                    ),
                  ),
                  if (_place case final place?) ...[
                    const SizedBox(height: 12),
                    Text(
                      place.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${place.point.latitude.toStringAsFixed(5)}, ${place.point.longitude.toStringAsFixed(5)}',
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _details,
                      enabled: !_busy,
                      maxLength: 200,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: t(
                          'Street, building and flat',
                          'الشارع والمبنى والشقة',
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ],
                  if (_error case final error?)
                    Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _busy || _place == null ? null : _share,
                    icon: const Icon(Icons.lock_outline),
                    label: Text(
                      t('Share for one delivery', 'مشاركة لتوصيل طلب واحد'),
                    ),
                  ),
                  if (_busy) const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Scanner extends StatefulWidget {
  const _Scanner();

  @override
  State<_Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<_Scanner> {
  bool _returned = false, _invalid = false;

  void _detect(BarcodeCapture capture) {
    if (_returned || !mounted || ModalRoute.isCurrentOf(context) != true) {
      return;
    }
    for (final barcode in capture.barcodes) {
      final code = referenceCode(barcode.rawValue ?? '', scanned: true);
      if (code != null) {
        _returned = true;
        Navigator.pop(context, code);
        return;
      }
    }
    if (!_invalid) setState(() => _invalid = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(_t(context, 'Scan customer QR code', 'مسح رمز العميل')),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: MobileScanner(
                  onDetect: _detect,
                  errorBuilder: (context, error) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        _t(
                          context,
                          'Camera unavailable. Allow camera access or enter the reference ID manually.',
                          'الكاميرا غير متاحة. اسمح بالوصول إلى الكاميرا أو أدخل الرقم المرجعي يدويًا.',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_invalid)
                Text(
                  _t(
                    context,
                    'Use a Masar customer QR code.',
                    'استخدم رمز عميل مسار.',
                  ),
                ),
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.keyboard_outlined),
                label: Text(
                    _t(context, 'Enter ID manually', 'إدخال الرقم يدويًا')),
              ),
            ],
          ),
        ),
      );
}
