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
import '../data/merchant_rates.dart';
import '../data/pickup_book.dart';
import '../domain/checkout_draft.dart';
import '../domain/oman_place.dart';
import 'cash_checkout_screen.dart';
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
  final _approximate = <int>{};
  final _drafts = <RecipientDraft>[];
  List<BulkOrder> _rows = [];
  Map<int, Branch> _branches = {};
  String? _error;
  String? _file;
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
    _approximate.clear();
    _drafts.clear();
    _pickupDraft.donationOmr = null;
    _pickupDraft.preferredCredit = null;
    for (final row in rows) {
      final branchPoint = _branches[row.branchId]?.point;
      final pin = branchPoint ?? importPoint(row);
      if (pin != null) {
        _pins[row.row] = pin;
        if (row.latitude == null && branchPoint == null) {
          _approximate.add(row.row);
        }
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

  Future<void> _template() async {
    await FilePicker.saveFile(
      fileName: 'Masar-orders.xlsx',
      bytes: bulkExcelTemplate(arabic: widget.loc.isArabic),
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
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
    final rows = parseBulkExcel(bytes.takeBytes(), arabic: widget.loc.isArabic);
    final branches = <int, Branch>{};
    if (rows.any((row) => row.branchId != null)) {
      for (final b in await BranchesRepositoryImpl(widget.client).directory()) {
        if (b.numericId case final id?) branches[id] = b;
      }
      for (final row in rows) {
        if (row.branchId != null && !branches.containsKey(row.branchId)) {
          throw FormatException(t('Row ${row.row} has an unknown branch ID.',
              'رقم الفرع غير معروف في الصف ${row.row}.'));
        }
      }
    }
    if (!mounted) return;
    _file = file.name;
    _branches = branches;
    _load(rows);
  }

  Future<void> _choose([BulkOrder? row]) async {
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
                center: _pins[row?.row] ??
                    _pickup?.point ??
                    const LatLng(23.588, 58.383))));
    if (place == null || !mounted) return;
    if (row == null) {
      _pickup = place;
    } else {
      _pins[row.row] = place.point;
      _approximate.remove(row.row);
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
      for (final row in _rows) {
        if (!mounted) return;
        final pin = _pins[row.row]!;
        final rate =
            await rates.select(row, pin, preferVip: customer != null && _vip);
        if (rate == null) {
          throw FormatException(t(
              'Row ${row.row} has no matching rate. Check service, carrier, branch and COD.',
              'لا يوجد سعر مطابق للصف ${row.row}. تحقّق من الخدمة والشركة والفرع والتحصيل.'));
        }
        stops.add(CheckoutStop(
            rate: rate,
            to: pin,
            count: 1,
            branch: _branches[row.branchId]?.label,
            branchConfirmed: row.branchId != null,
            address: row.address,
            customerConsentId: customer?.consentId));
      }
      checkout = CashCheckout.forStops(widget.client,
          from: pickup.point,
          pickup: pickup.name,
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final excel = widget.customer == null;
    final locked = _busy || _pending != null;
    final missing = _rows.length - _pins.length;
    final ready = _rows.isNotEmpty && missing == 0 && _pickup != null;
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
                      child: ListView.builder(
                          padding: reviewInset,
                          itemCount: _rows.length + 1,
                          itemBuilder: (context, i) {
                            if (i == 0) {
                              return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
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
                                                        'Add a name, Oman phone, address and contents for every order. Use coordinates or start the address with a city and a comma. Files stay on this device.',
                                                        'أدخل الاسم ورقم الهاتف العُماني والعنوان والمحتويات لكل طلب. أضف الإحداثيات أو ابدأ العنوان بالمدينة وفاصلة. يبقى الملف على جهازك.')),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                        t('The lowest available price is selected for each service unless a carrier ID is specified. Standard home delivery is the default.',
                                                            'نختار أقل سعر متاح لكل خدمة ما لم تحدد رقم الشركة. الخيار الافتراضي توصيل عادي للمنزل.'),
                                                        style: reviewNote),
                                                    const SizedBox(height: 12),
                                                    Wrap(spacing: 8, children: [
                                                      FilledButton.icon(
                                                          onPressed: locked
                                                              ? null
                                                              : () => _run(
                                                                  _pickFile),
                                                          icon: const Icon(Icons
                                                              .attach_file),
                                                          label: Text(t(
                                                              'Choose .xlsx',
                                                              'اختر ملف ‎.xlsx'))),
                                                      TextButton.icon(
                                                          onPressed: locked
                                                              ? null
                                                              : () => _run(
                                                                  _template),
                                                          icon: const Icon(Icons
                                                              .download_outlined),
                                                          label: Text(t(
                                                              'Template',
                                                              'تحميل القالب'))),
                                                    ]),
                                                    if (_file != null)
                                                      Text(_file!,
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis),
                                                  ]))),
                                    Card(
                                        child: ListTile(
                                            leading: const Icon(
                                                Icons.my_location,
                                                color: PortalStyle.blue),
                                            title: Text(widget.loc
                                                .tr('pickup_address')),
                                            subtitle: Text(_pickup?.name ??
                                                widget.loc.tr('set_pickup')),
                                            trailing:
                                                const Icon(Icons.chevron_right),
                                            onTap: locked
                                                ? null
                                                : () => _run(_choose))),
                                    if (!excel)
                                      SwitchListTile(
                                          title:
                                              Text(widget.loc.tr('quote_vip')),
                                          value: _vip,
                                          onChanged: locked
                                              ? null
                                              : (v) =>
                                                  setState(() => _vip = v)),
                                    if (excel && _rows.isNotEmpty) ...[
                                      Text(
                                          t('${_rows.length} orders · ${_approximate.length} area pins · $missing missing pins',
                                              '${_rows.length} طلب · ${_approximate.length} موقع تقريبي · $missing موقع ناقص'),
                                          style: reviewTitle),
                                      Text(
                                          t('Tap a row to set or correct its map pin. Check approximate locations before review.',
                                              'اضغط على الصف لتحديد موقعه أو تصحيحه. راجع المواقع التقريبية قبل المتابعة.'),
                                          style: reviewNote),
                                    ],
                                  ]);
                            }
                            final row = _rows[i - 1];
                            final point = _pins[row.row];
                            final branch = _branches[row.branchId];
                            final pinLabel = point == null
                                ? t('Choose a map pin',
                                    'اختر موقعاً على الخريطة')
                                : '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
                            return Card(
                                child: ListTile(
                              title: Text(
                                  '${excel ? '${row.row} · ' : ''}${_drafts[i - 1].name}'),
                              subtitle: Text([
                                '+968${_drafts[i - 1].phone}',
                                row.address,
                                if (branch != null) branch.label,
                                pinLabel
                              ].join('\n')),
                              trailing: Icon(
                                  point == null
                                      ? Icons.add_location_alt_outlined
                                      : _approximate.contains(row.row)
                                          ? Icons.location_searching
                                          : Icons.check_circle_outline,
                                  color: point == null
                                      ? Colors.red
                                      : _approximate.contains(row.row)
                                          ? Colors.orange
                                          : Colors.teal),
                              onTap: locked || !excel || branch?.point != null
                                  ? null
                                  : () => _run(() => _choose(row)),
                            ));
                          })))),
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
