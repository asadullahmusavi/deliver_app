import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../data/cash_checkout.dart';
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
  final _form = GlobalKey<FormState>();
  final _fields = <String, String>{};
  bool _busy = false;
  bool _donate = false;
  bool _cod = false;
  String? _error;
  CashCheckout get checkout => widget.checkout;
  String tr(String key) => widget.loc.tr(key);

  Future<void> _run(Future<void> Function() task) async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await task();
    } on AppException catch (e) {
      _error = switch (e.statusCode) {
        409 when checkout.batchId == null => 'checkout_changed',
        409 => 'booking_changed',
        403 when _cod => 'checkout_cod_forbidden',
        422 => 'checkout_invalid',
        503 => 'checkout_unavailable',
        _ => 'checkout_retry',
      };
    } on Exception {
      _error = 'checkout_retry';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _quote() => checkout.quote(
        _fields['pickup_address']!,
        _fields['checkout_destination']!,
        donate: _donate,
        codAmount: _cod ? _fields['checkout_goods']! : null,
      );

  Future<void> _book() => checkout.book(
        sender: _fields['checkout_sender']!,
        senderPhone: _fields['checkout_sender_phone']!,
        recipient: _fields['detail_recipient']!,
        recipientPhone: _fields['checkout_recipient_phone']!,
        contents: _fields['detail_contents']!,
      );

  Widget _field(String label, {int limit = 64, bool phone = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        key: ValueKey(label),
        initialValue: _fields[label],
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
          return phone && value.length != 8 ? tr('eight_digits') : null;
        },
        onChanged: (value) => _fields[label] = value,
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

  List<Widget> _options() => [
        if (checkout.rate.donationOmr case final donation?)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _donate,
            onChanged:
                _busy ? null : (value) => setState(() => _donate = value),
            title: Text("${tr('checkout_donation')} · $donation OMR"),
            subtitle: Text(tr('checkout_donation_hint')),
          ),
        if (checkout.rate.codEnabled)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _cod,
            onChanged: _busy ? null : (value) => setState(() => _cod = value),
            title: Text(tr('cod')),
            subtitle: Text(tr('checkout_goods_help')),
          ),
        if (_cod)
          TextFormField(
            key: const ValueKey('checkout_goods'),
            enabled: !_busy,
            initialValue: _fields['checkout_goods'],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            onChanged: (value) => _fields['checkout_goods'] = value,
          ),
      ];

  Widget _summary(CheckoutPrice price) => Card(
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _line(tr('pickup_address'), _fields['pickup_address']!),
              _line(
                  tr('checkout_destination'), _fields['checkout_destination']!),
              const Divider(),
              _line(
                  tr('shipping'), '${checkout.count} × ${price.perParcel} OMR'),
              _line(tr('pickup_fee'), '${price.pickupFee} OMR'),
              if (price.donation case final donation?)
                _line(tr('checkout_donation'), '$donation OMR'),
              const Divider(),
              _line(tr('total'), '${price.total} OMR'),
              if (price.goodsPerParcel case final goods?) ...[
                const Divider(),
                _line(tr('checkout_goods'), '${checkout.count} × $goods OMR'),
                Text(tr('checkout_goods_help')),
              ],
            ],
          ),
        ),
      );

  List<Widget> _review(CheckoutPrice price) => [
        if (!checkout.submitted)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                        checkout.edit();
                        _error = null;
                      }),
              child: Text(tr('back_edit')),
            ),
          ),
        if (!price.bookingEnabled)
          Text(tr(price.amountSupported
              ? 'checkout_disabled'
              : 'checkout_precision'))
        else ...[
          _field('checkout_sender'),
          _field('checkout_sender_phone', phone: true),
          _field('detail_recipient'),
          _field('checkout_recipient_phone', phone: true),
          _field('detail_contents', limit: 500),
          const SizedBox(height: 16),
          Text(tr('checkout_terms')),
          const SizedBox(height: 12),
          _button(checkout.submitted ? 'retry' : 'checkout_submit', _book),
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

  @override
  Widget build(BuildContext context) {
    final rate = checkout.rate;
    final price = checkout.price;
    final coordinates = NewShipmentController.coordinates;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(tr('review'))),
        backgroundColor: PortalStyle.mist,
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
                      Text(
                        '${rate.carrier} · ${tr('quote_${rate.service}')}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(checkout.branch ?? tr('home_delivery')),
                      _line(tr('quote_parcels'), '${checkout.count}'),
                      if (price == null) ...[
                        Text(tr('checkout_route')),
                        _field('pickup_address', limit: 255),
                        Text(
                          coordinates(checkout.from),
                          textDirection: TextDirection.ltr,
                        ),
                        _field('checkout_destination', limit: 255),
                        Text(
                          coordinates(checkout.to),
                          textDirection: TextDirection.ltr,
                        ),
                        const SizedBox(height: 16),
                        ..._options(),
                        _button('checkout_price', _quote),
                      ] else ...[
                        _summary(price),
                        if (checkout.batchId case final batch?)
                          ..._receipt(batch)
                        else
                          ..._review(price),
                      ],
                      if (_busy) const LinearProgressIndicator(),
                      if (_error case final error?)
                        Semantics(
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
