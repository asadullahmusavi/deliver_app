import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/config/env.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../branches/data/branches_repository_impl.dart';
import '../../branches/domain/branch.dart';
import '../../customer_reference/customer_reference.dart';
import '../../engagement/presentation/merchant_access.dart';
import '../../masar_ai/data/cloud_chat.dart';
import '../../masar_ai/data/portal_chat.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../data/booking_recovery.dart';
import '../data/bulk_excel.dart';
import '../data/cash_checkout.dart';
import '../data/excel_review.dart';
import '../data/merchant_rates.dart';
import '../data/oman_directory_repository.dart';
import '../data/order_document.dart';
import '../data/pickup_book.dart';
import '../domain/checkout_draft.dart';
import '../domain/oman_place.dart';
import 'cash_checkout_screen.dart';
import 'excel_import_screen.dart';
import 'order_attachment.dart';
import 'pickup_page.dart';
import 'review_style.dart';

Future<void> openMerchantOrders(
    BuildContext context, ApiClient client, AppLocaleController loc,
    {bool scan = false, Place? pickup}) async {
  final merchant = MerchantScope.maybeOf(context);
  if (merchant?.access != MerchantAccess.approved) {
    merchant?.refresh();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(loc.isArabic
            ? 'هذه الخدمة للتجار المعتمدين فقط'
            : 'An approved merchant account is required.')));
    return;
  }
  ApprovedCustomer? customer;
  PlatformFile? attachment;
  if (scan) {
    customer = await Navigator.push<ApprovedCustomer>(
        context,
        MaterialPageRoute(
            builder: (_) => MerchantReferenceScreen(client: client)));
    if (customer == null || !context.mounted) return;
  } else {
    attachment = await chooseOrderAttachment(context, loc.isArabic);
    if (attachment == null || !context.mounted) return;
  }
  await Navigator.push<void>(
      context,
      MaterialPageRoute(
          builder: (_) =>
              _OrderSetup(client, loc, customer, pickup, attachment)));
}

class _OrderSetup extends StatefulWidget {
  const _OrderSetup(this.client, this.loc, this.customer, this.initialPickup,
      this.attachment);
  final PlatformFile? attachment;
  final ApiClient client;
  final AppLocaleController loc;
  final ApprovedCustomer? customer;
  final Place? initialPickup;
  @override
  State<_OrderSetup> createState() => _OrderSetupState();
}

class _OrderSetupState extends State<_OrderSetup> {
  final _book = PickupBook(demo: false);
  final _pickupDraft = PickupDraft();
  late Place? _pickup = widget.initialPickup;
  final _pins = <int, LatLng>{};
  final _drafts = <RecipientDraft>[];
  List<BulkOrder> _rows = [];
  Map<int, Branch> _branches = {};
  String? _error;
  String? _importNotice;
  bool _readingPdf = false, _picking = false;
  // The picker may expose a one-shot stream. Keep the bounded upload only
  // while the merchant can retry a temporary failure on this screen.
  Uint8List? _retryPdf;
  ExcelReview? _excel;
  bool _busy = false, _vip = false;
  CashCheckout? _pending;
  String t(String en, String ar) => widget.loc.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    if (widget.attachment case final file?) {
      _run(() => _readFile(file));
    } else if (widget.customer case final c?) {
      _load([
        BulkOrder(
            row: 1,
            name: c.name,
            phone: c.phone,
            address: c.address,
            latitude: c.point.latitude,
            longitude: c.point.longitude,
            contents: '',
            service: 'standard')
      ]);
    }
  }

  void _load(List<BulkOrder> rows) {
    _rows = rows;
    _pins.clear();
    _drafts.clear();
    for (final row in rows) {
      final branchPoint = _branches[row.branchId]?.point;
      final pin = branchPoint ?? _excel?.pins[row.row] ?? importPoint(row);
      if (pin != null) {
        _pins[row.row] = pin;
      }
      _drafts.add(RecipientDraft()
        ..phone = row.phone.substring(4)
        ..name = row.name
        ..contents = row.contents
        ..cod = row.codAmount != null
        ..goods = row.codAmount ?? '');
    }
  }

  @override
  void dispose() {
    _retryPdf = null;
    _book.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } on FormatException catch (e) {
      _error = e.message;
    } on AppException catch (e) {
      _error = widget.loc.tr(e.code == 'outside_service_area'
          ? 'map_location_outside'
          : 'checkout_quote_retry');
    } catch (_) {
      _error = t(
          'Could not complete this step. Check the file and connection, then try again.',
          'تعذّر إكمال الخطوة. تحقّق من الملف والاتصال ثم حاول مجدداً.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFile() async {
    if (_busy || _picking || _pending != null) return;
    _picking = true;
    try {
      final file = await chooseOrderAttachment(context, widget.loc.isArabic);
      // Cancelling the picker must leave the previous error and retry intact.
      if (file != null && mounted) await _run(() => _readFile(file));
    } finally {
      _picking = false;
    }
  }

  Future<void> _readFile(PlatformFile file) async {
    _retryPdf = null;
    final extension = file.extension ?? '';
    _readingPdf = extension.trim().toLowerCase() == 'pdf';
    final bytes = BytesBuilder(copy: false);
    try {
      await for (final chunk in file.readAsByteStream()) {
        if (!mounted) return;
        if (bytes.length + chunk.length > OrderDocument.maxBytes) {
          throw FormatException(t('Maximum file size is 12 MB.',
              'الحد الأقصى لحجم الملف ١٢ ميغابايت.'));
        }
        bytes.add(chunk);
      }
    } on FormatException {
      rethrow;
    } on Exception {
      throw FormatException(t(
          'Could not open the attachment. Save a local copy and select it again.',
          'تعذّر فتح المرفق. احفظ نسخة محلية واخترها مجدداً.'));
    }
    if (!mounted) return;
    final data = bytes.takeBytes();
    await _import(OrderDocument.formatOf(extension, data), data);
  }

  Future<void> _import(String format, Uint8List data) async {
    _readingPdf = format == 'pdf';
    _retryPdf = null;
    final ChatApi chat =
        AppEnv.apiChat ? PortalChat(widget.client) : CloudChat();
    final ExcelReview review;
    try {
      final document =
          OrderDocument(widget.client, chat, arabic: widget.loc.isArabic);
      final result = await document.read(format, data);
      if (!mounted) return;
      final directory = await OmanDirectoryRepository.load(widget.client);
      if (!mounted) return;
      review = ExcelReview(result.sheet,
          initialPickup: widget.initialPickup, directory: directory);
      _importNotice = result.notice;
    } on RetryableDocumentError {
      if (mounted && _readingPdf && _excel == null) _retryPdf = data;
      rethrow;
    } finally {
      chat.close();
    }
    _excel = review;
    _pickupDraft
      ..details = ''
      ..donationOmr = null
      ..preferredCredit = null
      ..contactName = review.common('pickup_name')
      ..contactPhone = review.contactPhone;
  }

  Future<void> _reviewExcel() async {
    if (_pending != null) return _review();
    final review = _excel!;
    final rows = review.orders();
    if (review.rows
        .any((row) => review.pickupFor(row) == null || review.needsPin(row))) {
      return;
    }
    // The QR order flow can still select a default. An imported order
    // must always have a company explicitly chosen during review.
    if (rows.any((row) => row.carrierId == null)) {
      throw FormatException(t('Choose a delivery company for each order.',
          'اختر شركة توصيل لكل طلب.'));
    }
    final branches = <int, Branch>{};
    if (rows.any((row) => row.branchId != null)) {
      for (final b in await BranchesRepositoryImpl(widget.client).directory()) {
        if (b.numericId case final id?) branches[id] = b;
      }
      for (final (index, row) in rows.indexed) {
        if (row.branchId != null && branches[row.branchId]?.point == null) {
          throw FormatException(t('Check the branch ID for order ${index + 1}.',
              'تحقق من رقم الفرع للطلب ${index + 1}.'));
        }
      }
    }
    if (!mounted) return;
    _pickup = review.pickupFor(review.rows.first);
    _branches = branches;
    _load(rows);
    await _review();
  }

  Future<void> _choose([ExcelOrderDraft? row, bool pickup = false]) async {
    final origin = row == null || pickup;
    if (origin) {
      final account = await BookingRecovery.open(widget.client);
      await _book.load(account.accountId);
    }
    if (!mounted) return;
    final place = await Navigator.push<Place>(
        context,
        MaterialPageRoute(
            builder: (_) => PickupPage(
                loc: widget.loc,
                book: _book,
                destination: !origin,
                initialLink: origin ? null : row.shortLink,
                method: origin || row.shortLink == null
                    ? PickupMethod.search
                    : PickupMethod.link,
                center: (origin
                        ? (row == null ? null : _excel?.pickupFor(row)?.point)
                        : _excel?.pins[row.row]) ??
                    _excel?.pickup?.point ??
                    _pickup?.point ??
                    const LatLng(23.588, 58.383))));
    if (place == null || !mounted) return;
    if (row == null) {
      if (_excel == null) {
        _pickup = place;
      } else {
        _excel!.selectPickup(place);
      }
    } else if (pickup) {
      _excel!.selectRowPickup(row, place);
    } else {
      _excel!.selectPin(row, place);
    }
  }

  Future<void> _review() async {
    final customer = widget.customer;
    final pickup = _pickup!;
    var checkout = _pending;
    if (checkout == null) {
      if (customer != null && !customer.expiresAt.isAfter(DateTime.now())) {
        throw FormatException(t('Approval expired. Ask the customer again.',
            'انتهت الموافقة. اطلبها من العميل مرة أخرى.'));
      }
      final recovery = await BookingRecovery.open(widget.client);
      if (await recovery.pending() case final previous?) {
        final id = await recovery.receipt(previous);
        if (!mounted) return;
        final clear = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
                    title: Text(widget.loc.tr('recover_heading')),
                    content: Text(widget.loc.tr(
                        id == null ? 'recover_missing' : 'recover_existing')),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(widget.loc.tr('close'))),
                      FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(widget.loc.tr(id == null
                              ? 'recover_continue'
                              : 'booking_history'))),
                    ]));
        if (clear != true) return;
        await recovery.clear(previous);
        if (!mounted) return;
        if (id != null) {
          await Navigator.pushReplacement<void, void>(
              context,
              MaterialPageRoute(
                  builder: (_) => BookingHistoryScreen(
                      client: widget.client, loc: widget.loc, batchId: id)));
          return;
        }
      }
      final rates = MerchantRates(widget.client, pickup.point);
      final stops = <CheckoutStop>[];
      for (final (index, row) in _rows.indexed) {
        if (!mounted) return;
        final pin = _pins[row.row]!;
        final rate =
            await rates.select(row, pin, preferVip: customer != null && _vip);
        if (rate == null) {
          throw FormatException(t(
              'Order ${index + 1} has no matching rate. Check service, carrier, branch and COD.',
              'لا يوجد سعر مطابق للطلب ${index + 1}. تحقّق من الخدمة والشركة والفرع والتحصيل.'));
        }
        stops.add(CheckoutStop(
            rate: rate,
            to: pin,
            count: 1,
            branch: _branches[row.branchId]?.label,
            branchConfirmed: row.branchId != null,
            address: row.address,
            selectedPlace: _excel?.selectedPlaces[row.row],
            city: row.city,
            area: row.area,
            explicitPin: row.latitude != null && row.longitude != null,
            customerConsentId: customer?.consentId));
      }
      checkout = CashCheckout.forStops(widget.client,
          from: pickup.point,
          pickup: pickup.name,
          pickupPlace: pickup,
          pickups: _excel?.multiplePickups == true
              ? [for (final row in _excel!.rows) _excel!.pickupFor(row)!]
              : null,
          recovery: recovery,
          stops: stops,
          merchantImport: customer == null);
    }
    if (!mounted) return;
    final active = checkout;
    await Navigator.push<void>(
        context,
        MaterialPageRoute(
            builder: (_) => CashCheckoutScreen(widget.loc, active,
                pickupDraft: _pickupDraft, recipients: _drafts)));
    if (!mounted) return;
    if (active.batchId != null) {
      Navigator.pop(context);
    } else if (active.submitted) {
      _pending = active;
    } else {
      _pending = null;
      // Returning from payment keeps recipient edits and the original GPS pin.
      if (_excel case final review?) {
        for (final (i, draft) in _drafts.indexed) {
          final row = review.rows[i];
          final order = _rows[i];
          if (draft.contents != order.contents) {
            row.edit({'contents': draft.contents, 'quantity': ''});
          }
          if (draft.name != order.name) row.edit({'name': draft.name});
          if (draft.phone != order.phone.substring(4)) {
            row.edit({'phone': draft.phone});
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_excel case final review?) {
      return ExcelImportScreen(review,
          key: ObjectKey(review),
          loc: widget.loc,
          client: widget.client,
          importNotice: _importNotice,
          choosePickup: (row) => _run(() => _choose(row, true)),
          busy: _busy,
          error: _error,
          pending: _pending != null,
          replaceFile: _pickFile,
          choosePlace: (row) => _run(() => _choose(row)),
          onContinue: () => _run(_reviewExcel));
    }
    final excel = widget.customer == null;
    final pdfFailed = excel && _readingPdf && _error != null;
    final retry = _retryPdf;
    final locked = _busy || _pending != null;
    final ready =
        _rows.isNotEmpty && _rows.length == _pins.length && _pickup != null;
    return Theme(
        data: reviewTheme(context),
        child: Scaffold(
          appBar: AppBar(
              title: Text(excel
                  ? t('Import orders', 'استيراد الطلبات')
                  : t('Customer delivery', 'توصيل للعميل'))),
          body: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: ListView(padding: reviewInset, children: [
                        if (excel)
                          Card(
                              child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            _busy
                                                ? t('Masar AI is reading your orders…',
                                                    'مسار الذكي يقرأ طلباتك…')
                                                : pdfFailed
                                                    ? t('Could not import this PDF',
                                                        'تعذّر استيراد ملف PDF')
                                                    : t('Import up to 200 orders',
                                                        'استيراد حتى ٢٠٠ طلب'),
                                            style: reviewTitle),
                                        const SizedBox(height: 8),
                                        if (pdfFailed)
                                          Semantics(
                                              liveRegion: true,
                                              child: Text(_error!,
                                                  style: const TextStyle(
                                                      color: Colors.red)))
                                        else
                                          Text(t(
                                              'Review each order, choose any missing delivery companies and confirm payment.',
                                              'راجع الطلبات واختر شركات التوصيل الناقصة ثم أكّد الدفع.')),
                                        if (!locked) ...[
                                          const SizedBox(height: 12),
                                          if (pdfFailed && retry != null)
                                            Wrap(spacing: 8, children: [
                                              FilledButton.icon(
                                                  onPressed: () => _run(() =>
                                                      _import('pdf', retry)),
                                                  icon:
                                                      const Icon(Icons.refresh),
                                                  label: Text(t('Retry PDF',
                                                      'إعادة محاولة استيراد PDF'))),
                                              TextButton(
                                                  onPressed: _pickFile,
                                                  child: Text(t(
                                                      'Choose another file',
                                                      'اختر ملفاً آخر'))),
                                            ])
                                          else
                                            FilledButton.icon(
                                                onPressed: _pickFile,
                                                icon: const Icon(
                                                    Icons.attach_file),
                                                label: Text(pdfFailed
                                                    ? t('Choose another file',
                                                        'اختر ملفاً آخر')
                                                    : t('Attach Excel or PDF',
                                                        'إرفاق Excel أو PDF'))),
                                        ]
                                      ]))),
                        if (!excel) ...[
                          Card(
                              child: ListTile(
                                  leading: const Icon(Icons.my_location,
                                      color: PortalStyle.blue),
                                  title: Text(widget.loc.tr('pickup_address')),
                                  subtitle: Text(_pickup?.name ??
                                      widget.loc.tr('set_pickup')),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: locked ? null : () => _run(_choose))),
                          SwitchListTile(
                              title: Text(widget.loc.tr('quote_vip')),
                              value: _vip,
                              onChanged: locked
                                  ? null
                                  : (v) => setState(() => _vip = v)),
                          for (final (i, row) in _rows.indexed)
                            Card(
                                child: ListTile(
                                    title: Text(_drafts[i].name),
                                    subtitle: Text([
                                      '+968${_drafts[i].phone}',
                                      row.address,
                                      if (_pins[row.row] case final point?)
                                        '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
                                    ].join('\n')),
                                    trailing: const Icon(
                                        Icons.check_circle_outline,
                                        color: Colors.teal))),
                        ],
                      ])))),
          bottomNavigationBar: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!pdfFailed && _error != null)
                          Text(_error!,
                              style: const TextStyle(color: Colors.red)),
                        if (_busy) const LinearProgressIndicator(),
                        if (!excel)
                          FilledButton(
                              onPressed:
                                  _busy || !ready ? null : () => _run(_review),
                              child: Text(widget.loc.tr(_pending == null
                                  ? 'review_confirm'
                                  : 'retry'))),
                      ]))),
        ));
  }
}
