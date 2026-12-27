import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../data/cash_checkout.dart';
import '../domain/booking_estimate.dart';
import '../domain/checkout_input.dart';
import 'booking_labels.dart';
import 'new_shipment_controller.dart';

/// Separate route and form state keep the practice basket out of live requests.
class CashCheckoutScreen extends StatefulWidget {
  const CashCheckoutScreen(this.loc, this.checkout, {super.key});

  final AppLocaleController loc;
  final CashCheckout checkout;

  @override
  State<CashCheckoutScreen> createState() => _CashCheckoutScreenState();
}

class _CashCheckoutScreenState extends State<CashCheckoutScreen> {
  static const _addressLimit = 255;
  final _form = GlobalKey<FormState>();
  final _errorKey = GlobalKey();
  final _fields = <String, String>{};
  bool _busy = false;
  bool _donate = false;
  final _cod = <int>{};
  String? _error;
  CashCheckout get checkout => widget.checkout;
  String tr(String key) => widget.loc.tr(key);

  Future<void> _run(Future<void> Function() task) async {
    if (_busy) return;
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      // A fixed submit button can be far from the first incomplete recipient.
      final first = invalid.first;
      await WidgetsBinding.instance.endOfFrame;
      if (first.mounted) {
        await Scrollable.ensureVisible(first.context, alignment: .25);
      }
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    await _request(task);
  }

  Future<void> _request(Future<void> Function() task) async {
    final retry =
        checkout.price == null ? 'checkout_quote_retry' : 'checkout_retry';
    try {
      await task();
    } on AppException catch (e) {
      _error = switch (e.statusCode) {
        409 when checkout.batchId == null => 'checkout_changed',
        409 => 'booking_changed',
        403 when _cod.isNotEmpty => 'checkout_cod_forbidden',
        422 => 'checkout_invalid',
        503 => 'checkout_unavailable',
        _ => retry,
      };
    } on Exception {
      _error = retry;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (_error != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final target = _errorKey.currentContext;
            if (target != null) Scrollable.ensureVisible(target);
          });
        }
      }
    }
  }

  // Each stop keeps its own editable fields across quote changes.
  String _key(String label, int i) => i == 0 ? label : '$label-$i';

  @override
  void initState() {
    super.initState();
    _fields['pickup_address'] = checkout.pickup;
    for (final (i, stop) in checkout.stops.indexed) {
      _fields[_key('checkout_destination', i)] = stop.address;
    }
    // Only the initial map selection may request a price automatically.
    // Edits and retries require a fresh review before booking.
    if (checkout.price == null &&
        !checkout.submitted &&
        checkout.stops.isNotEmpty &&
        _fields.values.every((address) =>
            address.trim().isNotEmpty &&
            address.runes.length <= _addressLimit)) {
      _busy = true;
      unawaited(_request(_quote));
    }
  }

  Future<void> _quote() => checkout.quoteStops(
        _fields['pickup_address']!,
        [
          for (var i = 0; i < checkout.stops.length; i++)
            (
              address: _fields[_key('checkout_destination', i)]!,
              codAmount:
                  _cod.contains(i) ? _fields[_key('checkout_goods', i)]! : null,
            )
        ],
        donate: _donate,
      );

  Future<void> _book() => checkout.bookStops([
        for (var i = 0; i < checkout.stops.length; i++)
          (
            name: _fields[_key('detail_recipient', i)]!,
            phone: _fields[_key('checkout_recipient_phone', i)]!,
            contents: _fields[_key('detail_contents', i)]!,
          ),
      ]);

  Widget _field(String label,
      {int index = 0, int limit = 64, bool phone = false}) {
    final key = _key(label, index);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        key: ValueKey(key),
        initialValue: _fields[key],
        enabled: !_busy && !checkout.submitted,
        keyboardType: phone ? TextInputType.phone : TextInputType.text,
        textDirection: phone ? TextDirection.ltr : null,
        decoration: InputDecoration(
          labelText: tr(label),
          prefixText: phone ? '+968 ' : null,
        ),
        inputFormatters: [
          if (phone) FilteringTextInputFormatter.allow(CheckoutInput.digit),
          LengthLimitingTextInputFormatter(phone ? 8 : limit),
        ],
        validator: (value) {
          if (value == null || value.trim().isEmpty) return tr('required');
          if (value.runes.length > limit) return tr('checkout_invalid');
          return phone && value.length != 8 ? tr('eight_digits') : null;
        },
        onChanged: (value) => _fields[key] = value,
      ),
    );
  }

  Widget _button(String label, Future<void> Function() action) => FilledButton(
        onPressed: _busy ? null : () => _run(action),
        child: Text(tr(label), textAlign: TextAlign.center),
      );

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );

  Widget _stopHeader(int i) {
    final stop = checkout.stops[i];
    final rate = stop.rate;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(
          [
            if (checkout.stops.length > 1) "${tr('order_prefix')} ${i + 1}",
            rate.carrier,
            tr('quote_${rate.service}')
          ].join(' · '),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
            "${stop.branch ?? tr('home_delivery')} · ${tr('quote_parcels')} ${stop.count}"),
      ]),
    );
  }

  List<Widget> _options() => [
        if (checkout.donationOmr case final donation?)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _donate,
            onChanged:
                _busy ? null : (value) => setState(() => _donate = value),
            title: Text("${tr('checkout_donation')} · $donation OMR"),
            subtitle: Text(tr('checkout_donation_hint')),
          ),
        for (final (i, stop) in checkout.stops.indexed) ...[
          const Divider(height: 20),
          _stopHeader(i),
          _field('checkout_destination', index: i, limit: _addressLimit),
          Text(NewShipmentController.coordinates(stop.to),
              textDirection: TextDirection.ltr),
          if (stop.rate.codEnabled)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _cod.contains(i),
              onChanged: _busy
                  ? null
                  : (value) =>
                      setState(() => value ? _cod.add(i) : _cod.remove(i)),
              title: Text(tr('cod')),
              subtitle: Text(tr('checkout_goods_help')),
            ),
          if (_cod.contains(i))
            TextFormField(
              key: ValueKey(_key('checkout_goods', i)),
              enabled: !_busy,
              initialValue: _fields[_key('checkout_goods', i)],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: tr('checkout_goods'),
                suffixText: 'OMR',
                errorMaxLines: 3,
              ),
              validator: (value) =>
                  CashCheckout.normalizeGoods(value ?? '') == null
                      ? tr('checkout_cod_invalid')
                      : null,
              onChanged: (value) => _fields[_key('checkout_goods', i)] = value,
            ),
        ],
      ];

  // A donation is a deliberate addition, not a change to the courier price.
  bool _rateChanged(CheckoutPrice price) {
    final estimate = BookingEstimate.fromStops(checkout.stops).totalBaisa;
    if (estimate == null || checkout.submitted) return false;
    int baisa(String value) => int.parse(value.replaceAll('.', ''));
    return baisa(price.total) != estimate + baisa(price.donation ?? '0');
  }

  Widget _summary(CheckoutPrice price) => Card(
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _line(tr('pickup_address'), _fields['pickup_address']!),
              for (final (i, stop) in checkout.stops.indexed) ...[
                const Divider(),
                _stopHeader(i),
                _line(tr('checkout_destination'),
                    _fields[_key('checkout_destination', i)]!),
                _line(tr('shipping'),
                    '${stop.count} × ${price.stops[i].shipping} OMR'),
                if (price.stops[i].goods case final goods?) ...[
                  _line(tr('checkout_goods'), '${stop.count} × $goods OMR'),
                  Text(tr('checkout_goods_help')),
                ],
              ],
              const Divider(),
              _line(tr('pickup_fee'), '${price.pickupFee} OMR'),
              if (price.donation case final donation?)
                _line(tr('checkout_donation'), '$donation OMR'),
              const Divider(),
              if (_rateChanged(price))
                Semantics(
                  liveRegion: true,
                  child: Container(
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFF4DF),
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Text(tr('rate_total_changed'),
                        style: const TextStyle(color: Color(0xFF764300))),
                  ),
                ),
              _line(tr('total'), '${price.total} OMR'),
            ],
          ),
        ),
      );

  Widget _editOptions() {
    final options = [
      tr('pickup_address'),
      tr('checkout_destination'),
      if (checkout.stops.any((s) => s.rate.codEnabled)) tr('cod'),
      if (checkout.donationOmr != null) tr('checkout_donation'),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.edit_outlined),
      title: Text(tr('back_edit')),
      subtitle: Text(options.join(' · ')),
      trailing: const Icon(Icons.chevron_right),
      enabled: !_busy,
      onTap: () => setState(() {
        checkout.edit();
        _error = null;
      }),
    );
  }

  List<Widget> _review(CheckoutPrice price) => [
        if (!price.bookingEnabled)
          Text(tr(price.amountSupported
              ? 'checkout_disabled'
              : 'checkout_precision'))
        else ...[
          Text(tr('checkout_account')),
          for (var i = 0; i < checkout.stops.length; i++) ...[
            if (checkout.stops.length > 1)
              Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                      "${tr('order_prefix')} ${i + 1} · ${_fields[_key('checkout_destination', i)]}",
                      style: Theme.of(context).textTheme.titleMedium)),
            _field('detail_recipient', index: i),
            _field('checkout_recipient_phone', index: i, phone: true),
            _field('detail_contents', index: i, limit: 500),
          ],
          const SizedBox(height: 16),
          Text(tr('checkout_terms')),
        ],
      ];

  List<Widget> _receipt(String batch) => [
        Text(
          tr(checkout.bookingStatus == 'pending_review'
              ? 'checkout_pending'
              : bookingStatusLabel(checkout.bookingStatus)),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SelectableText(batch, textDirection: TextDirection.ltr),
        const SizedBox(height: 16),
        if (checkout.paymentId case final id?
            when checkout.status != 'void') ...[
          Text(tr('checkout_reference')),
          SelectableText(id, textDirection: TextDirection.ltr),
          _line(
            tr('current_status'),
            tr(cashStatusLabel(checkout.status)),
          ),
          _button('checkout_status', checkout.refreshStatus),
        ] else if (checkout.canCollect) ...[
          Text(tr('checkout_collection_hint')),
          const SizedBox(height: 12),
          _button('checkout_collection', checkout.requestCollection),
        ] else ...[
          Text(tr(cashStatusLabel(checkout.status))),
        ],
        if (LiveScope.maybeOf(context) case final client?)
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => Navigator.pushReplacement<void, void>(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => BookingHistoryScreen(
                            client: client, loc: widget.loc))),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(tr('booking_history')),
          ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(tr('close')),
        ),
      ];

  Widget? _primaryAction(CheckoutPrice? price) {
    if (checkout.batchId != null || (_busy && price == null)) return null;
    final label = price == null
        ? 'checkout_price'
        : checkout.submitted
            ? 'retry'
            : 'checkout_submit';
    return FilledButton(
      onPressed: _busy || price?.bookingEnabled == false
          ? null
          : () => _run(price == null ? _quote : _book),
      style: FilledButton.styleFrom(
        backgroundColor: PortalStyle.ink,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
      child: Text(tr(label),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = checkout.price;
    final coordinates = NewShipmentController.coordinates;
    final action = _primaryAction(price);
    final pinned = action != null &&
        MediaQuery.sizeOf(context).height >= 360 &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    return PopScope(
      // A pending price lookup can be left safely. Preserve in-flight bookings.
      canPop: !_busy || price == null,
      child: Scaffold(
        appBar: AppBar(title: Text(tr('review'))),
        backgroundColor: PortalStyle.mist,
        bottomNavigationBar: !pinned
            ? null
            : Material(
                color: Colors.white,
                child: SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 580),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                        child: action,
                      ),
                    ),
                  ),
                ),
              ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Form(
                key: _form,
                child: SingleChildScrollView(
                  key: ValueKey((price?.id, checkout.batchId)),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (price == null && _busy) ...[
                        const LinearProgressIndicator(),
                        const SizedBox(height: 16),
                        Semantics(
                          liveRegion: true,
                          child: Text(tr('checkout_pricing'),
                              textAlign: TextAlign.center),
                        ),
                      ] else if (price == null) ...[
                        Text(tr('checkout_route')),
                        _field('pickup_address', limit: _addressLimit),
                        Text(coordinates(checkout.from),
                            textDirection: TextDirection.ltr),
                        ..._options(),
                      ] else ...[
                        if (!checkout.submitted) _editOptions(),
                        _summary(price),
                        if (checkout.batchId case final batch?)
                          ..._receipt(batch)
                        else
                          ..._review(price),
                      ],
                      if (!pinned && action != null) ...[
                        const SizedBox(height: 16),
                        action,
                      ],
                      if (_busy && price != null)
                        const LinearProgressIndicator(),
                      if (_error case final error?)
                        Semantics(
                          key: _errorKey,
                          liveRegion: true,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              tr(error),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
