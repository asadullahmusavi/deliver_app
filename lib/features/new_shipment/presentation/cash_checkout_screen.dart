import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../data/cash_checkout.dart';
import '../domain/booking_estimate.dart';
import '../domain/checkout_draft.dart';
import 'booking_labels.dart';
import 'checkout_action_bar.dart';
import 'new_shipment_controller.dart';
import 'recipient_fields.dart';
import 'review_payments.dart';
import 'review_breakdown.dart';

/// Separate route and form state keep the practice basket out of live requests.
class CashCheckoutScreen extends StatefulWidget {
  const CashCheckoutScreen(this.loc, this.checkout,
      {this.pickupDraft,
      this.recipients,
      this.onChangePoint,
      this.onChangeBranch,
      super.key});

  final PickupDraft? pickupDraft;
  final List<RecipientDraft>? recipients;

  /// A null index edits pickup. Other indices select the corresponding stop.
  final ValueChanged<int?>? onChangePoint;
  final ValueChanged<int>? onChangeBranch;

  final AppLocaleController loc;
  final CashCheckout checkout;

  @override
  State<CashCheckoutScreen> createState() => _CashCheckoutScreenState();
}

enum _DeliveryEditor { closed, directions, options, collection }

class _CashCheckoutScreenState extends State<CashCheckoutScreen> {
  static const _addressLimit = 255;
  late final _contacts =
      List.generate(checkout.stops.length + 1, (_) => GlobalKey<FormState>());
  final _delivery = GlobalKey<FormState>();
  _DeliveryEditor _editor = _DeliveryEditor.closed;
  final _errorKey = GlobalKey();
  late final _pickup = widget.pickupDraft ?? PickupDraft();
  late final _recipients = widget.recipients ??
      List.generate(checkout.stops.length, (_) => RecipientDraft());
  bool _busy = false;
  String? _confirmedQuote;
  bool get _needsContact => checkout.recovery?.needsContact == true;
  bool get _needsPickupDetails {
    if (checkout.recovery == null) return false;
    final pin = checkout.pickup.trim();
    if (pin == NewShipmentController.coordinates(checkout.from)) return false;
    // A named area centre is not a doorstep. A neighbourhood plus district
    // or a coordinate selection already gives a driver a specific location.
    return !pin.contains(',') && !pin.contains('،');
  }

  bool get _donate =>
      _pickup.donationOmr != null &&
      _pickup.donationOmr == checkout.donationOmr;
  bool _cod(int i) => _recipients[i].cod;
  bool get _unsupportedCod => checkout.stops.indexed
      .any((entry) => _cod(entry.$1) && !entry.$2.rate.codEnabled);
  String? _error;
  CashCheckout get checkout => widget.checkout;
  String tr(String key) => widget.loc.tr(key);

  Future<void> _run(Future<void> Function() task) async {
    if (_busy) return;
    // Repricing only needs the route. Recipient data stays on the device
    // until the customer explicitly submits the quoted order.
    final forms = checkout.price == null ? [_delivery] : _contacts;
    final invalid = [
      for (final form in forms) ...?form.currentState?.validateGranularly()
    ];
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
        503 when e.code == 'booking_disabled' => 'booking_paused',
        _ when e.code == 'booking_pending' => 'recover_before_booking',
        _ when e.code == 'outside_service_area' => 'map_location_outside',
        409 when e.code == 'credit_unavailable' => 'credit_short',
        409 when checkout.batchId == null => 'checkout_changed',
        409 => 'booking_changed',
        403 when List.generate(_recipients.length, _cod).contains(true) =>
          'checkout_cod_forbidden',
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
    if (_needsContact && _pickup.contactName.isEmpty) {
      final name = checkout.recovery!.sender;
      if (name.runes.length <= 64) _pickup.contactName = name;
    }
    if (checkout.submitted && checkout.batchId == null) {
      _error = 'checkout_retry';
      return;
    }
    if (checkout.price != null) return;
    // A valid route goes directly to the recipient form. Only ask for
    // missing information if a saved draft cannot be priced as it stands.
    if (_unsupportedCod ||
        !_validAddress(_pickupAddress) ||
        checkout.stops.indexed.any((entry) =>
            !_validAddress(_destination(entry.$1)) ||
            (_cod(entry.$1) &&
                CashCheckout.normalizeGoods(_recipients[entry.$1].goods) ==
                    null))) {
      _editor = _DeliveryEditor.options;
    } else if (_needsPickupDetails && _pickup.details.trim().isEmpty) {
      _editor = _DeliveryEditor.directions;
    } else if (checkout.stops.isNotEmpty) {
      _busy = true;
      unawaited(_request(_quote));
    }
  }

  bool _validAddress(String address) =>
      address.trim().isNotEmpty && address.runes.length <= _addressLimit;

  // Only the map can change a pinned address. Unit and building information
  // can supplement that pin, but never replace it with a different city.
  String _address(String pin, String details) {
    if (!_validAddress(pin)) {
      return details.trim().isEmpty ? pin.trim() : details.trim();
    }
    return [pin.trim(), if (details.trim().isNotEmpty) details.trim()]
        .join(', ');
  }

  String get _pickupAddress => _address(checkout.pickup, _pickup.details);
  String _destination(int i) =>
      _address(checkout.stops[i].address, _recipients[i].details);

  Future<void> _quote() async {
    _confirmedQuote = null;
    await checkout.quoteStops(
      _pickupAddress,
      [
        for (var i = 0; i < checkout.stops.length; i++)
          (
            address: _destination(i),
            codAmount: _cod(i) ? _recipients[i].goods : null
          )
      ],
      donate: _donate,
    );
    _editor = _DeliveryEditor.closed;
  }

  Future<void> _refreshPrice() async {
    if (_busy || checkout.submitted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      checkout.edit();
    });
    await _request(_quote);
  }

  Future<void> _checkCredit() async {
    await _refreshPrice();
    if (!mounted || checkout.price == null || _error != null) return;
    if (checkout.creditCoversTotal) {
      setState(() => checkout.selectCredit(true));
    } else {
      final message =
          checkout.credit == null ? 'credit_missing' : 'credit_short';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(message))));
    }
  }

  Future<void> _book() => checkout.bookStops([
        for (final recipient in _recipients)
          (
            name: recipient.name,
            phone: recipient.phone,
            contents: recipient.contents
          ),
      ], pickupPhone: _pickup.contactPhone, pickupName: _pickup.contactName);

  Widget _location([int? index]) {
    final pin = index == null ? checkout.pickup : checkout.stops[index].address;
    final point = index == null ? checkout.from : checkout.stops[index].to;
    final details =
        index == null ? _pickup.details : _recipients[index].details;
    final label = index == null ? 'pickup_address' : 'checkout_destination';
    final mapped = _validAddress(pin);
    final coordinates = NewShipmentController.coordinates(point);
    final key = _key(label, index ?? 0);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (mapped) ...[
        Text(tr(label), style: Theme.of(context).textTheme.labelLarge),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.location_on_outlined),
          title: Text(pin),
          subtitle: pin == coordinates && widget.onChangePoint == null
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pin != coordinates)
                      Text(coordinates, textDirection: TextDirection.ltr),
                    if (widget.onChangePoint != null)
                      Text(tr('change_pin'),
                          style: const TextStyle(
                              color: PortalStyle.blue,
                              fontWeight: FontWeight.w600)),
                  ],
                ),
          trailing: widget.onChangePoint == null
              ? null
              : const Icon(Icons.edit_location_alt_outlined),
          enabled: !_busy,
          onTap: widget.onChangePoint == null
              ? null
              : () {
                  widget.onChangePoint!(index);
                  Navigator.pop(context);
                },
        ),
      ],
      if (!mapped || (index == null && _needsPickupDetails))
        TextFormField(
          key: ValueKey(mapped ? '${key}_details' : key),
          enabled: !_busy,
          initialValue: mapped
              ? details
              : details.isEmpty
                  ? pin
                  : details,
          decoration: InputDecoration(
            labelText: tr(mapped ? 'pickup_directions' : label),
            errorMaxLines: 2,
          ),
          validator: (value) {
            if ((!mapped || (index == null && _needsPickupDetails)) &&
                (value ?? '').trim().isEmpty) {
              return tr('required');
            }
            return _validAddress(_address(mapped ? pin : '', value ?? ''))
                ? null
                : tr('checkout_invalid');
          },
          onChanged: (value) {
            if (index == null) {
              _pickup.details = value;
            } else {
              _recipients[index].details = value;
            }
          },
        ),
      if (!mapped)
        Text(NewShipmentController.coordinates(point),
            textDirection: TextDirection.ltr),
    ]);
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

  List<Widget> _collection(int i) {
    final stop = checkout.stops[i];
    return [
      SwitchListTile(
          key: ValueKey(_key('cod-toggle', i)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          tileColor: PortalStyle.mist,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          controlAffinity: ListTileControlAffinity.leading,
          value: _cod(i),
          title: Text(tr('cod'),
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          subtitle: Text(
              tr(stop.rate.codEnabled
                  ? 'checkout_goods_help'
                  : _cod(i)
                      ? 'checkout_cod_forbidden'
                      : 'cod_hint'),
              style: const TextStyle(fontSize: 12)),
          onChanged: _busy || checkout.submitted
              ? null
              : (value) {
                  if (value && !stop.rate.codEnabled) {
                    explainCod(context, widget.loc);
                    return;
                  }
                  setState(() {
                    _recipients[i].cod = value;
                    if (_editor == _DeliveryEditor.closed) {
                      checkout.edit();
                      _editor = _DeliveryEditor.collection;
                    }
                  });
                }),
      if (_cod(i) && stop.rate.codEnabled)
        TextFormField(
          key: ValueKey(_key('checkout_goods', i)),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          enabled: !_busy,
          initialValue: _recipients[i].goods,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: tr('checkout_goods'),
            suffixText: 'OMR',
            errorMaxLines: 3,
          ),
          validator: (value) => CashCheckout.normalizeGoods(value ?? '') == null
              ? tr('cod_increment')
              : null,
          onChanged: (value) => _recipients[i].goods = value,
        ),
    ];
  }

  Widget _donation(String amount) => Card(
      color: const Color(0xfffff9f0),
      child: SwitchListTile(
          value: _donate,
          secondary: const Icon(Icons.favorite_border, color: PortalStyle.gold),
          title: Text(amount == '0.100'
              ? tr('donation')
              : "${tr('checkout_donation')} · $amount OMR"),
          subtitle: Text(tr('checkout_donation_hint')),
          onChanged: _busy || checkout.submitted
              ? null
              : (enabled) {
                  _pickup.donationOmr = enabled ? amount : null;
                  _refreshPrice();
                }));

  // A donation is a deliberate addition, not a change to the courier price.
  bool _rateChanged(CheckoutPrice price) {
    final estimate = BookingEstimate.fromStops(checkout.stops).totalBaisa;
    if (estimate == null || checkout.submitted) return false;
    int baisa(String value) => int.parse(value.replaceAll('.', ''));
    return baisa(price.total) != estimate + baisa(price.donation ?? '0');
  }

  bool _changedStop(CheckoutPrice price, int i) {
    final stop = checkout.stops[i];
    final previous = stop.rate;
    final current = price.stops[i];
    if (current.hours != null && previous.hours != current.hours) return true;
    if (previous.pickupBaisa == null || previous.priceBaisa == null) {
      return false;
    }
    final shipping = int.parse(current.shipping.replaceAll('.', ''));
    return previous.priceBaisa! - previous.pickupBaisa! !=
        shipping * stop.count;
  }

  bool _needsConfirmation(CheckoutPrice price) {
    if (checkout.submitted || !price.amountSupported) return false;
    // A single checkbox must cover every changed offer, even if differences
    // on two stops cancel each other out in the basket total.
    return _rateChanged(price) ||
        checkout.stops.indexed.any((entry) => _changedStop(price, entry.$1));
  }

  Widget _summary(CheckoutPrice price) => Card(
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (checkout.batchId != null) ...[
                _line(tr('pickup_address'), _pickupAddress),
                for (final (i, _) in checkout.stops.indexed) ...[
                  _stopHeader(i),
                  _line(tr('checkout_destination'), _destination(i)),
                  ..._charges(i, price),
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
              if (_needsConfirmation(price))
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _confirmedQuote == price.id,
                  onChanged: _busy
                      ? null
                      : (yes) => setState(() {
                            _confirmedQuote = yes == true ? price.id : null;
                          }),
                  title: Text(tr('accept_revised_terms')),
                ),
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
      title: Text(tr('edit_delivery')),
      subtitle: Text(options.join(' · ')),
      trailing: const Icon(Icons.chevron_right),
      enabled: !_busy,
      onTap: () => setState(() {
        checkout.edit();
        _editor = _DeliveryEditor.options;
        _error = null;
      }),
    );
  }

  List<Widget> _charges(int i, CheckoutPrice price) {
    final stop = checkout.stops[i];
    return [
      if (price.stops[i].hours case final hours?)
        _line(tr('checkout_eta'), '$hours ${tr('hours')}'),
      if (!checkout.submitted && _changedStop(price, i))
        Semantics(
          liveRegion: true,
          child: Text(
              widget.loc.tr('checkout_previous_offer', params: {
                'hours': '${stop.rate.hours}',
                'amount': stop.rate.priceOmr.toStringAsFixed(3),
              }),
              style: const TextStyle(color: Color(0xFF764300))),
        ),
      _line(tr('shipping'), '${stop.count} × ${price.stops[i].shipping} OMR'),
      if (price.stops[i].goods case final goods?) ...[
        _line(tr('checkout_goods'), '${stop.count} × $goods OMR'),
        Text(tr('checkout_goods_help')),
      ],
    ];
  }

  Widget _panel(List<Widget> children) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children)));

  Widget _reviewForm(CheckoutPrice? price) {
    final editable = !checkout.submitted && (!_busy || price == null);
    final editing = _editor == _DeliveryEditor.options;
    // Route changes can be repriced before any personal details are entered.
    return Form(
        key: _delivery,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _panel([
            if (checkout.recovery?.volatileOnly == true)
              Text(tr('checkout_memory_only')),
            if (editing || _editor == _DeliveryEditor.directions)
              _location()
            else ...[
              PickupSummary(widget.loc, checkout, _pickupAddress),
              if (!checkout.submitted) _editOptions(),
            ],
            if (_needsContact)
              Form(
                  key: _contacts.first,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(tr('pickup_contact_help')),
                        CheckoutContactField(
                          widget.loc,
                          'pickup_contact_name',
                          _pickup.contactName,
                          (v) => _pickup.contactName = v,
                          enabled: editable,
                        ),
                        CheckoutContactField(
                          widget.loc,
                          'pickup_contact_phone',
                          _pickup.contactPhone,
                          (v) => _pickup.contactPhone = v,
                          enabled: editable,
                          phone: true,
                        ),
                      ]))
            else
              Text(tr('checkout_account'),
                  style: const TextStyle(color: PortalStyle.muted)),
          ]),
          for (final (i, stop) in checkout.stops.indexed)
            _panel([
              if (editing)
                _location(i)
              else
                Row(children: [
                  CircleAvatar(
                      radius: 13,
                      backgroundColor: PortalStyle.blue,
                      foregroundColor: Colors.white,
                      child: Text('${i + 1}',
                          style: const TextStyle(fontSize: 13))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(_destination(i),
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                ]),
              const SizedBox(height: 8),
              Form(
                  key: _contacts[i + 1],
                  child: Semantics(
                      label: tr('recipient_heading'),
                      container: true,
                      child: RecipientFields(
                        widget.loc,
                        _recipients[i],
                        key: ObjectKey(_recipients[i]),
                        index: i,
                        enabled: editable,
                        last: i == checkout.stops.length - 1,
                      ))),
              const SizedBox(height: 10),
              if (!checkout.submitted) ..._collection(i),
              _stopHeader(i),
              if (widget.onChangeBranch != null &&
                  !checkout.submitted &&
                  !editing)
                Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                        onPressed:
                            _busy ? null : () => widget.onChangeBranch!(i),
                        icon: const Icon(Icons.storefront_outlined),
                        label: Text(stop.branch == null
                            ? tr('branch_pickup')
                            : tr('change_btn')))),
              if (price != null) ..._charges(i, price),
            ]),
          if (editing) ...[
            if (checkout.donationOmr case final donation?)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _donate,
                onChanged: _busy
                    ? null
                    : (value) => setState(
                        () => _pickup.donationOmr = value ? donation : null),
                title: Text("${tr('checkout_donation')} · $donation OMR"),
                subtitle: Text(tr('checkout_donation_hint')),
              ),
          ],
        ]));
  }

  List<Widget> _checkoutContent(CheckoutPrice? price) => [
        if (price == null && _busy) ...[
          const LinearProgressIndicator(),
          Semantics(
              liveRegion: true,
              child: Text(tr('checkout_pricing'), textAlign: TextAlign.center)),
        ],
        _reviewForm(price),
        if (price != null) ...[
          CompanySplit(widget.loc, checkout.stops, price),
          _summary(price),
          if (!checkout.submitted && checkout.donationOmr != null)
            _donation(checkout.donationOmr!),
          if (!checkout.submitted)
            AbsorbPointer(
                absorbing: _busy,
                child: ReviewPayments(widget.loc,
                    credit: checkout.credit,
                    onRefresh: _checkCredit,
                    covered: checkout.creditCoversTotal,
                    selectedCredit: checkout.useCredit,
                    onCredit: (value) =>
                        setState(() => checkout.selectCredit(value)))),
          Text(tr(!price.amountSupported
              ? 'checkout_precision'
              : checkout.useCredit
                  ? 'credit_terms'
                  : 'checkout_terms')),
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
                            client: client, loc: widget.loc, batchId: batch))),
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
      onPressed: _busy ||
              _unsupportedCod ||
              price?.amountSupported == false ||
              (price != null &&
                  checkout.useCredit &&
                  !checkout.creditCoversTotal) ||
              (price != null &&
                  _needsConfirmation(price) &&
                  _confirmedQuote != price.id)
          ? null
          : () => _run(price == null ? _quote : _book),
      style: FilledButton.styleFrom(
        backgroundColor: PortalStyle.blue,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(tr(label),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        if (price != null && checkout.useCredit)
          Text(tr('credit'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = checkout.price;
    final insets = MediaQuery.viewInsetsOf(context);
    final action = _primaryAction(price);
    final compact = insets.bottom > 0 &&
        MediaQuery.sizeOf(context).height - insets.bottom < 200;
    return PopScope(
      canPop: !_busy || price == null,
      child: Scaffold(
        appBar: compact ? null : AppBar(title: Text(tr('review'))),
        backgroundColor: PortalStyle.mist,
        bottomNavigationBar: action == null
            ? null
            : CheckoutActionBar(
                loc: widget.loc,
                price: price,
                submitted: checkout.submitted,
                busy: _busy,
                onExpireRefresh: _refreshPrice,
                action: checkout.submitted
                    ? action
                    : Row(children: [
                        Flexible(
                            flex: 2,
                            child: OutlinedButton(
                                onPressed: _busy
                                    ? null
                                    : () => Navigator.maybePop(context),
                                child: Text(tr('back_edit'),
                                    textAlign: TextAlign.center))),
                        const SizedBox(width: 8),
                        Expanded(flex: 3, child: action)
                      ])),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: SingleChildScrollView(
                key: ValueKey(checkout.batchId),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (checkout.batchId case final batch?) ...[
                      _summary(price!),
                      ..._receipt(batch),
                    ] else
                      ..._checkoutContent(price),
                    if (_busy && price != null) const LinearProgressIndicator(),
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
    );
  }
}
