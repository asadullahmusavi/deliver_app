import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/localization/app_locale_controller.dart';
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
      Text(DemoBasket.amount(amount), style: const TextStyle(fontWeight: FontWeight.bold)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final basket = widget.basket;
    return Scaffold(
      appBar: AppBar(title: Text(tr('review')), actions: [
        Padding(padding: const EdgeInsets.all(12), child: Text(tr('demo_badge'))),
      ]),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Form(
          key: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Card(child: ListTile(
                leading: const Icon(Icons.home_outlined),
                title: Text(widget.origin),
                subtitle: Text('${basket.orders.length} ${tr('orders')} · ${tr('each_shipment_bonus')}'),
              )),
              for (int i = 0; i < basket.orders.length; i++)
                _Recipient(basket.orders[i], widget.loc, () => setState(() {}), i + 1),
              Card(child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('split'), style: Theme.of(context).textTheme.titleMedium),
                  for (final entry in basket.byCarrier.entries) line(entry.key, entry.value),
                  const Divider(),
                  line(tr('shipping'), basket.shipping),
                  line(tr('pickup_fee'), 500),
                  if (basket.donation) line(tr('donation'), 100),
                  const Divider(),
                  line(tr('total'), basket.total),
                  Text(tr('simulation')),
                ]),
              )),
              Card(color: const Color(0xFFFFF9EF), child: SwitchListTile(
                title: Text(tr('donation')), secondary: const Icon(Icons.favorite_border),
                value: basket.donation, onChanged: (v) => setState(() => basket.donation = v),
              )),
              Card(child: Column(children: [
                for (final online in [true, false])
                  ListTile(
                    leading: Icon(online ? Icons.credit_card : Icons.payments_outlined),
                    title: Text(tr(online ? 'online' : 'cash')),
                    selected: online == basket.online,
                    trailing: Icon(online == basket.online ? Icons.radio_button_checked : Icons.radio_button_off),
                    onTap: () => setState(() => basket.online = online),
                  ),
                ListTile(enabled: false, leading: const Icon(Icons.wallet_outlined),
                    title: Text(tr('credit')), subtitle: Text(tr('unavailable'))),
              ])),
            ]),
          ),
        ),
      ))),
      bottomNavigationBar: SafeArea(child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('back_edit'))),
          Expanded(child: FilledButton(onPressed: complete,
              child: Text("${tr('complete')} · ${DemoBasket.amount(basket.total)}", textAlign: TextAlign.center))),
        ]),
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
    return Card(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$number · ${order.address}', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: order.recipient,
          decoration: InputDecoration(labelText: tr('detail_recipient')),
          validator: requiredText, onChanged: (value) => order.recipient = value,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: order.phone, keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
          decoration: InputDecoration(labelText: tr('phone'), prefixText: '+968 '),
          validator: (value) => value?.length == 8 ? null : tr('eight_digits'),
          onChanged: (value) => order.phone = value,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: order.contents, validator: requiredText,
          decoration: InputDecoration(labelText: tr('detail_contents')),
          onChanged: (value) => order.contents = value,
        ),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(tr('cod')),
            value: order.cod, onChanged: (value) { order.cod = value; refresh(); }),
        if (order.cod)
          TextFormField(
            initialValue: order.collection,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: tr('collect'), suffixText: 'OMR'),
            validator: (value) => RegExp(r'^\d+(\.\d{1,3})?$').hasMatch(value ?? '') &&
                (double.tryParse(value ?? '') ?? 0) > 0 ? null : tr('invalid_amount'),
            onChanged: (value) => order.collection = value,
          ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: order.carrier,
          decoration: InputDecoration(labelText: tr(order.pickup ? 'branch_pickup' : 'home_delivery')),
          items: [
            for (final quote in order.options)
              DropdownMenuItem(value: quote.carrier,
                  child: Text('${quote.carrier} · ${quote.priceOmr.toStringAsFixed(3)} OMR')),
          ],
          onChanged: (value) { if (value != null) order.carrier = value; refresh(); },
        ),
      ]),
    ));
  }
}
