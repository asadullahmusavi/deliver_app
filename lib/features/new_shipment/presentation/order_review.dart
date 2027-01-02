import 'package:flutter/material.dart';
import '../../engagement/presentation/merchant_access.dart';

import '../../../core/localization/app_locale_controller.dart';
import 'review_breakdown.dart';
import 'review_style.dart';
import 'recipient_fields.dart';
import 'review_payments.dart';
import '../domain/checkout_input.dart';
import '../domain/order_draft.dart';
import 'carrier_panel.dart';
import 'demo_payment.dart';

class OrderReview extends StatefulWidget {
  const OrderReview(this.loc, this.basket, this.origin,
      {this.chooseSampleCarrier = false, super.key});
  final bool chooseSampleCarrier;
  final AppLocaleController loc;
  final DemoBasket basket;
  final String origin;

  @override
  State<OrderReview> createState() => _OrderReviewState();
}

class _OrderReviewState extends State<OrderReview> {
  final form = GlobalKey<FormState>();

  void complete() {
    if (form.currentState!.validate()) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final basket = widget.basket;
    final count = basket.orders.length;
    final separatePickups = basket.orders
            .map((order) =>
                (order.selectedPickup?.name, order.selectedPickup?.point))
            .toSet()
            .length >
        1;
    return Theme(
        data: reviewTheme(context),
        child: Scaffold(
          appBar: reviewBar(widget.loc, preview: true),
          body: SafeArea(
              child: Form(
                  key: form,
                  child: SingleChildScrollView(
                      padding: reviewInset,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!separatePickups)
                              Card(
                                  child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: PickupRows(widget.loc,
                                          widget.origin, count, count * 10))),
                            for (final (i, order) in basket.orders.indexed) ...[
                              if (separatePickups)
                                Card(
                                    child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: PickupRows(
                                            widget.loc,
                                            order.selectedPickup?.name ??
                                                widget.origin,
                                            1,
                                            10))),
                              _Recipient(order, widget.loc,
                                  () => setState(() {}), i + 1),
                              // Keep sample services inside the explicitly labelled preview.
                              if (widget.chooseSampleCarrier)
                                CarrierPanel(
                                  widget.loc,
                                  order,
                                  (branch) => setState(() {
                                    order.pickup = branch;
                                    if (!branch &&
                                        order.carrier == 'Genakom VIP') {
                                      order.carrier = 'Daleeli';
                                    }
                                  }),
                                  (name) =>
                                      setState(() => order.carrier = name),
                                  preview: true,
                                ),
                            ],
                            Card(
                                child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(tr('split'), style: reviewTitle),
                                          for (final entry
                                              in basket.byCarrier.entries)
                                            ReviewCompany(
                                                entry.key,
                                                shipmentCount(
                                                    widget.loc,
                                                    basket.orders
                                                        .where((o) =>
                                                            o.carrier ==
                                                            entry.key)
                                                        .length),
                                                reviewAmount(entry.value))
                                        ]))),
                            Card(
                                child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ReviewLine(
                                              "${tr('shipping')} (${shipmentCount(widget.loc, count)})",
                                              DemoBasket.amount(
                                                  basket.shipping)),
                                          ReviewLine(
                                              tr('review_fee'),
                                              DemoBasket.amount(
                                                  DemoBasket.pickupFee)),
                                          if (basket.donation)
                                            ReviewLine(tr('donation'),
                                                DemoBasket.amount(100)),
                                          const Divider(
                                              height: 16, color: reviewBorder),
                                          ReviewLine(tr('total'),
                                              DemoBasket.amount(basket.total),
                                              total: true),
                                          const SizedBox(height: 5),
                                          Text(tr('simulation'),
                                              style: reviewNote)
                                        ]))),
                            ReviewDonation(widget.loc, basket.donation,
                                (v) => setState(() => basket.donation = v)),
                            DemoPayment(widget.loc),
                          ])))),
          bottomNavigationBar: Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom),
              child: Material(
                  color: Colors.white,
                  shape: const Border(top: BorderSide(color: reviewBorder)),
                  child: SafeArea(
                      top: false,
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: ReviewActions(widget.loc,
                              action: ReviewButton(tr('finish_demo'),
                                  onPressed: complete)))))),
        ));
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
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ReviewDestination(number, order.address, reviewAmount(order.baisa)),
        const SizedBox(height: 7),
        LayoutBuilder(builder: (context, box) {
          final name = TextFormField(
              initialValue: order.recipient,
              decoration: InputDecoration(hintText: tr('review_name')),
              validator: requiredText,
              onChanged: (value) => order.recipient = value);
          final phone = TextFormField(
              initialValue: order.phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              inputFormatters: [CheckoutInput.phoneFormatter],
              decoration: const InputDecoration(
                  hintText: '9xxxxxxx',
                  prefixIcon: PhonePrefix(),
                  prefixIconConstraints:
                      BoxConstraints(minWidth: 48, minHeight: 40)),
              validator: (v) =>
                  CheckoutInput.validPhone(v ?? '') ? null : tr('eight_digits'),
              onChanged: (v) => order.phone = CheckoutInput.digits(v));
          if (box.maxWidth < MediaQuery.textScalerOf(context).scale(290)) {
            return Column(children: [name, const SizedBox(height: 7), phone]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: name),
            const SizedBox(width: 7),
            Expanded(child: phone)
          ]);
        }),
        const SizedBox(height: 7),
        TextFormField(
            initialValue: order.contents,
            validator: requiredText,
            decoration: InputDecoration(hintText: tr('review_description')),
            onChanged: (v) => order.contents = v),
        const SizedBox(height: 8),
        SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            tileColor: const Color(0xfff0f3f8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Text(tr('cod'), style: reviewTitle),
            subtitle: Text(
                tr(MerchantScope.maybeOf(context)?.access?.label ?? 'cod_hint'),
                style: reviewNote),
            value: order.cod,
            onChanged: (value) {
              if (value) {
                explainCod(context, loc, preview: true);
                return;
              }
              order.cod = value;
              refresh();
            }),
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
        Text(
            "${tr(order.pickup ? 'branch_pickup' : 'home_delivery')}  ·  ${order.carrier}",
            style: const TextStyle(fontSize: 13, color: Color(0xff116171))),
        Text("${tr('checkout_eta')} · ${order.quote.hours} ${tr('hours')}",
            style: reviewNote),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
              child: DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: order.carrier,
            style: const TextStyle(fontSize: 13, color: reviewInk),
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
          )),
          TextButton.icon(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.edit_outlined, size: 14),
              label: Text(tr('review_edit')))
        ]),
      ]),
    ));
  }
}
