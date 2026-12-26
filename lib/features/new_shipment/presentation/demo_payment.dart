import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../domain/checkout_input.dart';
import '../domain/order_draft.dart';

class DemoPayment extends StatefulWidget {
  const DemoPayment(this.loc, this.basket, {super.key});
  final AppLocaleController loc;
  final DemoBasket basket;

  @override
  State<DemoPayment> createState() => _DemoPaymentState();
}

class _DemoPaymentState extends State<DemoPayment> {
  int step = 0;
  String method = 'card';
  String name = '';
  String phone = '';
  String code = '';
  bool invalid = false;

  void go(int next) => setState(() {
    step = next;
    invalid = false;
    code = '';
  });

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final total = DemoBasket.amount(widget.basket.total);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Icon(Icons.lock_outline, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(child: Text(tr(['last_step', 'phone_signup', 'verify',
                  widget.basket.online ? 'online' : 'cash'][step]),
                  style: Theme.of(context).textTheme.titleMedium)),
              const CloseButton(),
            ]),
            Text(tr('simulation'), style: const TextStyle(color: Color(0xFF955204))),
            const SizedBox(height: 16),
            if (step == 0) ...[
              Card(child: ListTile(leading: const Icon(Icons.phone_android),
                  title: Text(tr('phone_signup')), onTap: () => go(1))),
              for (final key in ['google', 'email_login'])
                Card(child: ListTile(
                  enabled: false,
                  leading: Icon(key == 'google' ? Icons.account_circle : Icons.email_outlined),
                  title: Text(tr(key)), subtitle: Text(tr('unavailable')),
                )),
            ],
            if (step == 1) ...[
              TextFormField(
                key: const ValueKey('sender'),
                initialValue: name,
                decoration: InputDecoration(labelText: tr('name')),
                onChanged: (value) => name = value.trim(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('phone'),
                initialValue: phone,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(CheckoutInput.digit),
                  LengthLimitingTextInputFormatter(8),
                ],
                decoration: InputDecoration(labelText: tr('phone'), prefixText: '+968 '),
                onChanged: (value) => phone = CheckoutInput.digits(value),
              ),
              if (invalid) Text(tr('invalid_sender')),
            ],
            if (step == 2) ...[
              Text('+968 $phone', textDirection: TextDirection.ltr),
              const SizedBox(height: 12),
              TextField(
                autofocus: true, textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 24, letterSpacing: 10),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(CheckoutInput.digit),
                  LengthLimitingTextInputFormatter(4),
                ],
                decoration: InputDecoration(hintText: '••••', errorText: invalid ? tr('four_digits') : null),
                onChanged: (value) => code = value,
              ),
              Text(tr('four_digits')),
            ],
            if (step == 3) ...[
              Text(total, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              if (widget.basket.online)
                Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                  for (final key in ['card', 'apple', 'transfer'])
                    ChoiceChip(label: Text(tr(key)), selected: method == key,
                        onSelected: (_) => setState(() => method = key)),
                ]),
            ],
            if (step > 0) ...[
              const SizedBox(height: 16),
              Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, runSpacing: 8, children: [
                TextButton(onPressed: () => go(step - 1),
                    child: Text(tr(step == 2 ? 'change_number' : 'back'))),
                FilledButton(
                  onPressed: () {
                    if ((step == 1 && (name.isEmpty || phone.length != 8)) ||
                        (step == 2 && code.length != 4)) {
                      setState(() => invalid = true);
                    } else if (step == 3) {
                      Navigator.pop(context, true);
                    } else {
                      go(step + 1);
                    }
                  },
                  child: Text(tr(step == 1 ? 'demo_code' : step == 2 ? 'confirm' : 'finish_demo')),
                ),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}
