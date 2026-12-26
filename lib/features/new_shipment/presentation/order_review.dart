import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../../engagement/presentation/merchant_signup.dart';
import '../domain/checkout_input.dart';
import '../domain/order_draft.dart';
import 'demo_payment.dart';

class OrderReview extends StatefulWidget {
  const OrderReview(this.loc, this.basket, this.origin, {super.key});
  final AppLocaleController loc;
  final DemoBasket basket;
  final String origin;

  @override
  State<OrderReview> createState() => _OrderReviewState();
}

class _OrderReviewState extends State<OrderReview> {
  final form = GlobalKey<FormState>();

  Future<void> complete() async {
    if (!form.currentState!.validate()) return;
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => DemoPayment(widget.loc, widget.basket),
    );
    if (mounted && done == true) Navigator.pop(context, true);
  }

  Widget line(String label, int amount) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(label)),
          Text(DemoBasket.amount(amount),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final basket = widget.basket;
    final addresses =
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
          child: Text(tr('simulation'),
              style: const TextStyle(fontSize: 13, color: PortalStyle.muted))),
      Card(
          child: ListTile(
        leading: const Icon(Icons.home_outlined),
        title: Text(widget.origin),
        subtitle: Text(
            '${tr('orders')}: ${basket.orders.length} · ${tr('each_shipment_bonus')}'),
      )),
      for (int i = 0; i < basket.orders.length; i++)
        _Recipient(basket.orders[i], widget.loc, () => setState(() {}), i + 1),
    ]);
    final summary =
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(
          child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('split'), style: Theme.of(context).textTheme.titleMedium),
          for (final entry in basket.byCarrier.entries)
            line(entry.key, entry.value),
          const Divider(),
          line(tr('shipping'), basket.shipping),
          line(tr('pickup_fee'), DemoBasket.pickupFee),
          if (basket.donation) line(tr('donation'), 100),
          const Divider(),
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
                gradient: PortalStyle.navy,
                borderRadius: BorderRadius.circular(14)),
            child: DefaultTextStyle.merge(
                style: const TextStyle(color: Colors.white, fontSize: 16),
                child: line(tr('total'), basket.total)),
          ),
        ]),
      )),
      Card(
          color: const Color(0xFFFFF9EF),
          child: SwitchListTile(
            title: Text(tr('donation')),
            secondary: const Icon(Icons.favorite_border),
            value: basket.donation,
            onChanged: (v) => setState(() => basket.donation = v),
          )),
      Card(
          child: Column(children: [
        for (final online in [true, false])
          ListTile(
            leading: Icon(online ? Icons.credit_card : Icons.payments_outlined),
            title: Text(tr(online ? 'online' : 'cash')),
            selected: online == basket.online,
            trailing: Icon(online == basket.online
                ? Icons.radio_button_checked
                : Icons.radio_button_off),
            onTap: () => setState(() => basket.online = online),
          ),
        ListTile(
            enabled: false,
            leading: const Icon(Icons.wallet_outlined),
            title: Text(tr('credit')),
            subtitle: Text(tr('unavailable'))),
      ])),
    ]);
    // Keep one form and one scroll position for the whole order, even when
    // the summary fits alongside the recipient details in a desktop window.
    final wide = MediaQuery.sizeOf(context).width >= 920;
    return Scaffold(
      backgroundColor: PortalStyle.mist,
      appBar: AppBar(title: Text(tr('review')), actions: [
        Padding(
            padding: const EdgeInsets.all(12), child: PreviewBadge(widget.loc)),
      ]),
      body: SafeArea(
          child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Form(
              key: form,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(wide ? 24 : 10),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Expanded(flex: 6, child: addresses),
                            const SizedBox(width: 16),
                            Expanded(flex: 5, child: summary),
                          ])
                    : Column(children: [addresses, summary]),
              )),
        ),
      )),
      bottomNavigationBar: Material(
          color: Colors.white,
          child: SafeArea(
            child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(tr('back_edit'))),
                        if (wide) const Spacer(),
                        const SizedBox(width: 8),
                        Expanded(
                            child: FilledButton(
                                onPressed: complete,
                                child: Text(
                                    "${tr('complete')} · ${DemoBasket.amount(basket.total)}",
                                    textAlign: TextAlign.center))),
                      ])),
                )),
          )),
    );
  }
}

class _Recipient extends StatelessWidget {
  const _Recipient(this.order, this.loc, this.refresh, this.number);
  final OrderDraft order;
  final AppLocaleController loc;
  final VoidCallback refresh;
  final int number;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    String? requiredText(String? value) =>
        value == null || value.trim().isEmpty ? tr('required') : null;
    return Card(
        child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
              radius: 16,
              backgroundColor: PortalStyle.blue,
              child: Text('$number',
                  style: const TextStyle(color: Colors.white, fontSize: 14))),
          const SizedBox(width: 10),
          Expanded(
              child: Text(order.address,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16))),
        ]),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: order.recipient,
          decoration: InputDecoration(labelText: tr('detail_recipient')),
          validator: requiredText,
          onChanged: (value) => order.recipient = value,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: order.phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          inputFormatters: [
            FilteringTextInputFormatter.allow(CheckoutInput.digit),
            LengthLimitingTextInputFormatter(8)
          ],
          decoration:
              InputDecoration(labelText: tr('phone'), prefixText: '+968 '),
          validator: (value) => value?.length == 8 ? null : tr('eight_digits'),
          onChanged: (value) => order.phone = CheckoutInput.digits(value),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: order.contents,
          validator: requiredText,
          decoration: InputDecoration(labelText: tr('detail_contents')),
          onChanged: (value) => order.contents = value,
        ),
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('cod')),
            value: order.cod,
            onChanged: (value) {
              order.cod = value;
              refresh();
            }),
        if (order.cod)
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                  onPressed: () =>
                      showMerchantSignup(context, loc, previewOnly: true),
                  icon: const Icon(Icons.storefront_outlined),
                  label: Text(tr('merchant_title')))),
        if (order.cod)
          TextFormField(
            initialValue: order.collection,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            decoration:
                InputDecoration(labelText: tr('collect'), suffixText: 'OMR'),
            validator: (value) {
              final amount = CheckoutInput.decimal(value ?? '');
              return RegExp(r'^\d+(\.\d{1,3})?$').hasMatch(amount) &&
                      (double.tryParse(amount) ?? 0) > 0
                  ? null
                  : tr('invalid_amount');
            },
            onChanged: (value) =>
                order.collection = CheckoutInput.decimal(value),
          ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: order.carrier,
          decoration: InputDecoration(
              labelText: tr(order.pickup ? 'branch_pickup' : 'home_delivery')),
          items: [
            for (final quote in order.options)
              DropdownMenuItem(
                  value: quote.carrier,
                  child: Text(
                      '${quote.carrier} · ${quote.priceOmr.toStringAsFixed(3)} OMR')),
          ],
          onChanged: (value) {
            if (value != null) order.carrier = value;
            refresh();
          },
        ),
      ]),
    ));
  }
}
