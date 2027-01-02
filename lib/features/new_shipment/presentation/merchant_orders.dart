import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../branches/data/branches_repository_impl.dart';
import '../../branches/domain/branch.dart';
import '../../customer_reference/customer_reference.dart';
import '../../engagement/presentation/merchant_access.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../data/booking_recovery.dart';
import '../data/bulk_excel.dart';
import '../data/cash_checkout.dart';
import '../data/excel_review.dart';
import '../data/merchant_rates.dart';
import '../data/pickup_book.dart';
import '../domain/checkout_draft.dart';
import '../domain/oman_place.dart';
import 'cash_checkout_screen.dart';
import 'excel_import_screen.dart';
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
  if (scan) {
    customer = await Navigator.push<ApprovedCustomer>(
        context,
        MaterialPageRoute(
            builder: (_) => MerchantReferenceScreen(client: client)));
    if (customer == null || !context.mounted) return;
  }
  await Navigator.push<void>(
      context,
      MaterialPageRoute(
          builder: (_) => _OrderSetup(client, loc, customer, pickup)));
}

class _OrderSetup extends StatefulWidget {
  const _OrderSetup(this.client, this.loc, this.customer, this.initialPickup);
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
  ExcelReview? _excel;
  bool _busy = false, _vip = false;
  CashCheckout? _pending;
  String t(String en, String ar) => widget.loc.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    if (widget.customer case final c?) {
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
    final files = await FilePicker.pickFiles(
        type: FileType.custom, allowedExtensions: ['xlsx']);
    if (files.isEmpty || !mounted) return;
    final file = files.single;
    final bytes = BytesBuilder(copy: false);
    if (file.extension?.toLowerCase() != 'xlsx') {
      throw FormatException(
          t('Choose an Excel .xlsx file.', 'اختر ملف Excel بصيغة ‎.xlsx'));
    }
    await for (final chunk in file.readAsByteStream()) {
      if (bytes.length + chunk.length > bulkExcelMaxBytes) {
        throw FormatException(t('Maximum file size is 4 MB.',
            'الحد الأقصى لحجم الملف ٤ ميغابايت.'));
      }
      bytes.add(chunk);
    }
    if (!mounted) return;
    final arabic = widget.loc.isArabic;
    final workbook = ExcelWorkbook.open(bytes.takeBytes(), arabic: arabic);
    final names = workbook.sheetNames;
    final index = names.length == 1
        ? 0
        : await showDialog<int>(
            context: context,
            builder: (ctx) => SimpleDialog(
                    title:
                        Text(t('Choose the orders sheet', 'اختر ورقة الطلبات')),
                    children: [
                      for (final (i, name) in names.indexed)
                        SimpleDialogOption(
                            onPressed: () => Navigator.pop(ctx, i),
                            child: Text(name)),
                    ]));
    if (index == null || !mounted) return;
    final review = ExcelReview(OrderSheet(workbook.read(index), arabic: arabic),
        initialPickup: widget.initialPickup);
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
    if (review.pickup == null || review.rows.any(review.needsPin)) return;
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
    _pickup = review.pickup;
    _branches = branches;
    _load(rows);
    await _review();
  }

  Future<void> _choose([ExcelOrderDraft? row]) async {
    if (row == null) {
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
                destination: row != null,
                initialLink: row?.shortLink,
                method: row?.shortLink == null
                    ? PickupMethod.search
                    : PickupMethod.link,
                center: _excel?.pins[row?.row] ??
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
          busy: _busy,
          error: _error,
          pending: _pending != null,
          replaceFile: () => _run(_pickFile),
          choosePlace: (row) => _run(() => _choose(row)),
          onContinue: () => _run(_reviewExcel));
    }
    final excel = widget.customer == null;
    final locked = _busy || _pending != null;
    final ready =
        _rows.isNotEmpty && _rows.length == _pins.length && _pickup != null;
    return Theme(
        data: reviewTheme(context),
        child: Scaffold(
          appBar: AppBar(
              title: Text(excel
                  ? t('Excel orders', 'طلبات Excel')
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
                                            t('1–200 orders · One pickup',
                                                '١–٢٠٠ طلب · استلام واحد'),
                                            style: reviewTitle),
                                        const SizedBox(height: 6),
                                        Text(t(
                                            'Choose your Excel file. Review the orders and add any missing details before payment.',
                                            'اختر ملف Excel الخاص بك. راجع الطلبات وأكمل البيانات الناقصة قبل الدفع.')),
                                        const SizedBox(height: 8),
                                        Text(
                                            t('Standard home delivery and the lowest available rate apply unless you specify a service, branch or carrier.',
                                                'نختار أقل سعر متاح للتوصيل العادي إلى المنزل ما لم تحدد الخدمة أو الفرع أو الشركة.'),
                                            style: reviewNote),
                                        const SizedBox(height: 12),
                                        FilledButton.icon(
                                            onPressed: locked
                                                ? null
                                                : () => _run(_pickFile),
                                            icon: const Icon(Icons.attach_file),
                                            label: Text(t('Choose .xlsx',
                                                'اختر ملف ‎.xlsx'))),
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
                        if (_error != null)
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
