import 'dart:async';

import 'package:flutter/material.dart';
import '../../engagement/presentation/merchant_access.dart';
import 'review_style.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../../account/data/wallet_statement.dart';
import '../../account/presentation/wallet_screen.dart';
import '../data/cash_checkout.dart';
import '../domain/booking_estimate.dart';
import '../domain/checkout_draft.dart';
import 'booking_labels.dart';
import 'bulk_review.dart';
import 'checkout_action_bar.dart';
import 'new_shipment_controller.dart';
import 'recipient_fields.dart';
import 'review_payments.dart';
import 'review_breakdown.dart';

/// Separate route and form state keep the practice basket out of live requests.
class CashCheckoutScreen extends StatefulWidget {
  const CashCheckoutScreen(this.loc, this.checkout,
      {this.pickupDraft,
      this.pickupDrafts,
      this.onChangePickup,
      this.recipients,
      this.onChangePoint,
      this.onChangeBranch,
      super.key});

  final PickupDraft? pickupDraft;
  final List<PickupDraft>? pickupDrafts;
  final ValueChanged<int>? onChangePickup;
  final List<RecipientDraft>? recipients;

  /// A null index edits pickup. Other indices select the corresponding stop.
  final ValueChanged<int?>? onChangePoint;
  final ValueChanged<int>? onChangeBranch;

  final AppLocaleController loc;
  final CashCheckout checkout;

  @override
  State<CashCheckoutScreen> createState() => _CashCheckoutScreenState();
}

class _CashCheckoutScreenState extends State<CashCheckoutScreen> {
  static const _addressLimit = 255;
  late final _contacts =
      List.generate(checkout.stops.length, (_) => GlobalKey<FormState>());
  final _delivery = GlobalKey<FormState>();
  bool _editing = false;
  Timer? _reprice;
  final _errorKey = GlobalKey();
  late final _pickup = widget.pickupDraft ?? PickupDraft();
  late final _pickups = widget.pickupDrafts ??
      List.generate(checkout.stops.length, (i) =>
          i == 0 || checkout.pickups == null ? _pickup : PickupDraft());
  late final _recipients = widget.recipients ??
      List.generate(checkout.stops.length, (_) => RecipientDraft());
  bool _busy = false;
  String? _confirmedQuote;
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
    if (checkout.submitted && checkout.batchId == null) {
      _error = 'checkout_retry';
      return;
    }
    if (checkout.price != null) return;
    // A valid route goes directly to the recipient form. Only ask for
    // missing information if a saved draft cannot be priced as it stands.
    if (!_readyForQuote) {
      _editing = true;
    } else {
      _busy = true;
      unawaited(_request(_quote));
    }
  }

  bool get _readyForQuote =>
      checkout.stops.isNotEmpty &&
      !_unsupportedCod &&
      _validAddress(_pickupAddress) &&
      checkout.stops.indexed.every((entry) {
        final i = entry.$1;
        return _validAddress(_pickupFor(i)) &&
            _validAddress(_destination(i)) &&
            (!_cod(i) ||
                CashCheckout.normalizeGoods(_recipients[i].goods) != null);
      });

  // Never allow submission of the previous quote while an amount is changing.
  void _pricingInputChanged() {
    _reprice?.cancel();
    setState(() {
      checkout.edit();
      _error = null;
    });
    if (!_readyForQuote) return;
    _reprice = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _busy || checkout.submitted || !_readyForQuote) return;
      setState(() => _busy = true);
      unawaited(_request(_quote));
    });
  }

  @override
  void dispose() {
    _reprice?.cancel();
    super.dispose();
  }

  bool _validAddress(String address) =>
      address.trim().isNotEmpty && address.runes.length <= _addressLimit;

  // Preserve selected map labels. Only missing or invalid labels need repair.
  String _address(String pin, String details) {
    if (!_validAddress(pin)) {
      return details.trim().isEmpty ? pin.trim() : details.trim();
    }
    return [pin.trim(), if (details.trim().isNotEmpty) details.trim()]
        .join(', ');
  }

  String _pickupFor(int i) =>
      _address(checkout.pickupAt(i).name, _pickups[i].details);
  String get _pickupAddress => _pickupFor(0);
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
      preferredCredit: _pickup.preferredCredit,
      pickupAddresses: checkout.pickups == null
          ? null
          : List.generate(checkout.stops.length, _pickupFor),
    );
    _editing = false;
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

  void _selectCredit(bool value) {
    setState(() {
      checkout.selectCredit(value);
      _pickup.preferredCredit = checkout.useCredit;
    });
  }

  Future<void> _checkCredit() async {
    await _refreshPrice();
    if (!mounted || checkout.price == null || _error != null) return;
    if (checkout.creditCoversTotal) {
      _selectCredit(true);
    } else {
      final message =
          checkout.credit == null ? 'credit_missing' : 'credit_short';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(message))));
    }
  }

  Future<void> _book() async {
    if (checkout.merchantImport && !checkout.submitted) {
      final amount = checkout.price!.total;
      final count = checkout.count;
      final method = tr(checkout.useCredit ? 'credit' : 'cash');
      final accepted = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(widget.loc.isArabic ? 'تأكيد جميع الطلبات ($count)' : 'Confirm all $count orders?'),
        content: Text('$method · $amount OMR'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('close'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('confirm'))),
        ],
      ));
      if (accepted != true || !mounted) return;
    }
    await checkout.bookStops([
      for (final recipient in _recipients)
        (
          name: recipient.name,
          phone: recipient.phone,
          contents: recipient.contents
        ),
    ], pickupPhone: _pickup.contactPhone, pickupName: _pickup.contactName);
  }

  Widget _location([int? index, int pickupIndex = 0]) {
    final source = checkout.pickupAt(pickupIndex);
    final pin = index == null ? source.name : checkout.stops[index].address;
    final point = index == null ? source.point : checkout.stops[index].to;
    final approximate = index == null
        ? source.approximate
        : checkout.stops[index].selectedPlace?.approximate == true;
    final canEdit = index == null && widget.onChangePickup != null ||
        widget.onChangePoint != null;
    final details =
        index == null ? _pickups[pickupIndex].details : _recipients[index].details;
    final label = index == null ? 'pickup_address' : 'checkout_destination';
    final mapped = _validAddress(pin);
    final coordinates = NewShipmentController.coordinates(point);
    final key = _key(label, index ?? pickupIndex);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (mapped) ...[
        Text(tr(label), style: Theme.of(context).textTheme.labelLarge),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.location_on_outlined),
          title: Text(pin),
          subtitle: (pin == coordinates || approximate) && !canEdit
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pin != coordinates && !approximate)
                      Text(coordinates, textDirection: TextDirection.ltr),
                    if (canEdit)
                      Text(tr('change_pin'),
                          style: const TextStyle(
                              color: PortalStyle.blue,
                              fontWeight: FontWeight.w600)),
                  ],
                ),
          trailing: !canEdit
              ? null
              : const Icon(Icons.edit_location_alt_outlined),
          enabled: !_busy,
          onTap: !canEdit
              ? null
              : () {
                  if (index == null && widget.onChangePickup != null) {
                    widget.onChangePickup!(pickupIndex);
                  } else {
                    widget.onChangePoint!(index);
                  }
                  Navigator.pop(context);
                },
        ),
      ],
      if (!mapped)
        TextFormField(
          key: ValueKey(key),
          enabled: !_busy,
          initialValue: details.isEmpty ? pin : details,
          decoration: InputDecoration(
            labelText: tr(label),
            errorMaxLines: 2,
          ),
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return tr('required');
            }
            return _validAddress(value ?? '') ? null : tr('checkout_invalid');
          },
          onChanged: (value) {
            if (index == null) {
              _pickups[pickupIndex].details = value;
            } else {
              _recipients[index].details = value;
            }
            _pricingInputChanged();
          },
        ),
      if (!mapped && !approximate)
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
          dense: true,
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
                      : switch (MerchantScope.maybeOf(context)?.access) {
                          MerchantAccess.approved =>
                            'merchant_rate_unavailable',
                          MerchantAccess.pending => 'merchant_state_pending',
                          MerchantAccess.rejected => 'merchant_state_rejected',
                          MerchantAccess.loading => 'merchant_state_loading',
                          MerchantAccess.unavailable =>
                            'merchant_state_unavailable',
                          _ => 'cod_hint',
                        }),
              style: const TextStyle(fontSize: 12)),
          onChanged: _busy || checkout.submitted
              ? null
              : (value) {
                  if (value && !stop.rate.codEnabled) {
                    explainCod(context, widget.loc);
                    return;
                  }
                  _recipients[i].cod = value;
                  _pricingInputChanged();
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
          onChanged: (value) {
            _recipients[i].goods = value;
            _pricingInputChanged();
          },
        ),
    ];
  }

  Widget _donation(String amount) => ReviewDonation(
      widget.loc,
      _donate,
      _busy || checkout.submitted
          ? null
          : (enabled) {
              _pickup.donationOmr = enabled ? amount : null;
              _refreshPrice();
            },
      amount: amount);

  String _shippingTotal(CheckoutPrice price) =>
      reviewAmount(checkout.stops.indexed.fold<int>(
          0, (sum, entry) => sum + stopBaisa(price, entry.$1, entry.$2.count)));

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
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (checkout.batchId != null) ...[
                _line(tr('pickup_address'), _pickupAddress),
                if (checkout.merchantImport)
                  BulkReview(widget.loc, checkout, _recipients, enabled: false)
                else for (final (i, _) in checkout.stops.indexed) ...[
                  _stopHeader(i),
                  if (checkout.multiplePickups && i > 0)
                    _line(tr('pickup_address'), _pickupFor(i)),
                  _line(tr('checkout_destination'), _destination(i)),
                  ..._charges(i, price),
                ],
              ],
              ReviewLine(
                  "${tr('shipping')} (${shipmentCount(widget.loc, checkout.count)})",
                  '${_shippingTotal(price)} OMR'),
              ReviewLine(tr('review_fee'), '${price.pickupFee} OMR'),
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
              ReviewLine(tr('total'), '${price.total} OMR', total: true),
              if (checkout.batchId == null)
                Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                        tr(!price.amountSupported
                            ? 'checkout_precision'
                            : checkout.useCredit
                                ? 'credit_terms'
                                : 'checkout_terms'),
                        style: reviewNote)),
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
    return TextButton.icon(
      style: TextButton.styleFrom(
          minimumSize: const Size(32, 26),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 5)),
      icon: const Icon(Icons.edit_outlined, size: 14),
      label: Text(tr('edit_delivery'), style: const TextStyle(fontSize: 12)),
      onPressed: _busy
          ? null
          : () => setState(() {
                _editing = true;
              }),
    );
  }

  List<Widget> _charges(int i, CheckoutPrice price) {
    final stop = checkout.stops[i];
    return [
      if (checkout.batchId != null && price.stops[i].hours != null)
        _line(tr('checkout_eta'), '${price.stops[i].hours} ${tr('hours')}'),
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
      if (checkout.batchId != null || stop.count > 1)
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

  Widget _service(int index, CheckoutPrice? price, bool editing) {
    final stop = checkout.stops[index];
    final branch = stop.branch;
    final hours = price?.stops[index].hours ?? stop.rate.hours;
    final distance = stop.branchDistanceKm;
    final title = [
      stop.rate.carrier,
      if (branch != null) branch,
      if (stop.rate.service == 'vip') tr('quote_vip')
    ].join(' · ');
    final detail = [
      if (distance != null)
        widget.loc
            .tr('branch_distance', params: {'n': distance.toStringAsFixed(1)}),
      tr('checkout_eta')
    ].join(' · ');
    final change =
        widget.onChangeBranch == null || checkout.submitted || editing || _busy
            ? null
            : () => widget.onChangeBranch!(index);
    return Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 3, children: [
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                color: const Color(0xffedfcfc),
                child: Text(
                    tr(branch == null ? 'home_delivery' : 'branch_pickup'),
                    style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xff116171),
                        fontWeight: FontWeight.bold))),
            Text(title, style: const TextStyle(fontSize: 13, color: reviewInk)),
          ]),
          Wrap(spacing: 4, children: [
            Text('$detail ·', style: reviewNote),
            Text("$hours ${tr('hours')}", style: reviewNote)
          ]),
          if (change != null)
            Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(children: [
                  Expanded(
                      child: InkWell(
                          onTap: change,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                              constraints: const BoxConstraints(minHeight: 41),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                  border: Border.all(color: reviewBorder),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Row(children: [
                                Expanded(
                                    child: Text(
                                        [
                                          if (branch != null &&
                                              !branch
                                                  .contains(stop.rate.carrier))
                                            '${stop.rate.carrier} ·',
                                          branch ?? tr('home_delivery'),
                                          if (distance != null)
                                            "(${distance.toStringAsFixed(1)} ${tr('km')})",
                                          if (price != null)
                                            '— ${reviewAmount(stopBaisa(price, index, stop.count))}'
                                        ].join(' '),
                                        style: const TextStyle(fontSize: 13))),
                                const Icon(Icons.unfold_more, size: 16)
                              ])))),
                  const SizedBox(width: 6),
                  TextButton.icon(
                      onPressed: change,
                      style: TextButton.styleFrom(
                          foregroundColor: reviewInk,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          minimumSize: const Size(58, 38)),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: Text(tr('review_edit'),
                          style: const TextStyle(fontSize: 13))),
                ]))
        ]));
  }

  Widget _reviewForm(CheckoutPrice? price) {
    final editable = !checkout.submitted && (!_busy || price == null);
    final editing = _editing;
    // Route changes can be repriced before any personal details are entered.
    return Form(
        key: _delivery,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _panel([
            if (checkout.recovery?.volatileOnly == true)
              Text(tr('checkout_memory_only')),
            if (editing)
              _location()
            else ...[
              PickupSummary(widget.loc, checkout, _pickupAddress,
                  edit: checkout.submitted || checkout.merchantImport || checkout.stops.first.customerConsentId != null ? null : _editOptions()),
            ],
          ]),
          if (checkout.merchantImport)
            Card(
              child: ExpansionTile(
                key: ValueKey(price != null && _needsConfirmation(price)),
                initiallyExpanded: price != null && _needsConfirmation(price),
                title: Text(shipmentCount(widget.loc, checkout.count),
                    style: reviewTitle),
                childrenPadding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  BulkReview(widget.loc, checkout, _recipients,
                      enabled: !_busy && editable),
                ],
              ),
            )
          else for (final (i, stop) in checkout.stops.indexed)
            _panel([
              if (checkout.multiplePickups && i > 0)
                if (editing)
                  _location(null, i)
                else
                  _line(tr('pickup_address'), _pickupFor(i)),
              if (editing)
                _location(i)
              else
                ReviewDestination(
                    i + 1,
                    _destination(i),
                    price == null
                        ? null
                        : reviewAmount(stopBaisa(price, i, stop.count))),
              Form(
                  key: _contacts[i],
                  child: Semantics(
                      label: tr('recipient_heading'),
                      container: true,
                      child: RecipientFields(
                        widget.loc,
                        _recipients[i],
                        key: ObjectKey(_recipients[i]),
                        lockedContact: stop.customerConsentId != null,
                        index: i,
                        enabled: editable,
                        last: i == checkout.stops.length - 1,
                      ))),
              const SizedBox(height: 10),
              if (!checkout.submitted) ..._collection(i),
              _service(i, price, editing),
              if (price != null) ..._charges(i, price),
            ]),
          if (editing && price == null) ...[
            if (checkout.donationOmr case final donation?)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _donate,
                onChanged: _busy
                    ? null
                    : (value) {
                        _pickup.donationOmr = value ? donation : null;
                        _pricingInputChanged();
                      },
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
          if (!checkout.submitted)
            if (checkout.donationOmr case final amount?)
              _donation(amount)
            else
              ReviewDonation(widget.loc, false, null, unavailable: true),
          if (!checkout.submitted)
            AbsorbPointer(
                absorbing: _busy,
                child: ReviewPayments(widget.loc,
                    credit: checkout.credit,
                    onRefresh: _checkCredit,
                    covered: checkout.creditCoversTotal,
                    selectedCredit: checkout.useCredit,
                    onCredit: _selectCredit)),
          // Preview only. The API checks funds again under a lock on submission.
          if (!checkout.submitted &&
              checkout.useCredit &&
              checkout.creditCoversTotal)
            _line(tr('wallet_after'),
                balanceAfterPayment(checkout.credit!, price.total)),
          if (!checkout.submitted)
            if (LiveScope.maybeOf(context) case final client?)
              TextButton.icon(
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: Text(tr('wallet_view')),
                onPressed: _busy
                    ? null
                    : () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) =>
                                    WalletScreen(client, widget.loc)));
                        if (mounted && !checkout.submitted) {
                          await _refreshPrice();
                        }
                      },
              ),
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
    final retryQuote = price == null && _error != null;
    final label =
        retryQuote || checkout.submitted ? 'retry' : 'checkout_submit';
    return ReviewButton(
      tr(label),
      onPressed: _busy ||
              (price == null && !retryQuote) ||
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
        child: Theme(
          data: reviewTheme(context),
          child: Scaffold(
            appBar: compact ? null : reviewBar(widget.loc),
            backgroundColor: const Color(0xfff5f6fb),
            bottomNavigationBar: action == null
                ? null
                : CheckoutActionBar(
                    loc: widget.loc,
                    price: price,
                    submitted: checkout.submitted,
                    busy: _busy,
                    onExpireRefresh: _refreshPrice,
                    warnOnly: true,
                    action: checkout.submitted
                        ? action
                        : ReviewActions(widget.loc,
                            action: action, busy: _busy)),
            body: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: double.infinity),
                  child: SingleChildScrollView(
                    key: ValueKey(checkout.batchId),
                    padding: reviewInset,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (checkout.batchId case final batch?) ...[
                          _summary(price!),
                          ..._receipt(batch),
                        ] else
                          ..._checkoutContent(price),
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
        ));
  }
}
