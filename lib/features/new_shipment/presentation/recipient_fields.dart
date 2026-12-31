import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../domain/checkout_draft.dart';
import '../domain/checkout_input.dart';

/// Keep the checkout draft in memory across price refreshes and map edits.
/// Checkout owns the form and validates the fields before submission.
class RecipientFields extends StatelessWidget {
  const RecipientFields(
    this.loc,
    this.draft, {
    this.index = 0,
    this.enabled = true,
    this.last = true,
    this.lockedContact = false,
    super.key,
  });

  final AppLocaleController loc;
  final RecipientDraft draft;
  final int index;
  final bool enabled, last, lockedContact;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(builder: (context, box) {
            final name = CheckoutContactField(
              loc,
              'detail_recipient',
              draft.name,
              (v) => draft.name = v,
              index: index,
              enabled: enabled && !lockedContact,
            );
            final phone = CheckoutContactField(
              loc,
              'checkout_recipient_phone',
              draft.phone,
              (v) => draft.phone = v,
              index: index,
              enabled: enabled && !lockedContact,
              phone: true,
            );
            if (box.maxWidth < MediaQuery.textScalerOf(context).scale(290)) {
              return Column(children: [name, phone]);
            }
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: name),
              const SizedBox(width: 8),
              Expanded(child: phone)
            ]);
          }),
          CheckoutContactField(
            loc,
            'detail_contents',
            draft.contents,
            (v) => draft.contents = v,
            index: index,
            enabled: enabled,
            limit: 500,
            last: last,
          ),
        ],
      );
}

class CheckoutContactField extends StatelessWidget {
  const CheckoutContactField(
    this.loc,
    this.label,
    this.value,
    this.onChanged, {
    required this.enabled,
    this.index = 0,
    this.limit = 64,
    this.phone = false,
    this.last = false,
    super.key,
  });

  final AppLocaleController loc;
  final String label, value;
  final ValueChanged<String> onChanged;
  final int index, limit;
  final bool enabled, phone, last;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: TextFormField(
        key: ValueKey(index == 0 ? label : '$label-$index'),
        initialValue: value,
        enabled: enabled,
        keyboardType: phone ? TextInputType.phone : TextInputType.text,
        textDirection: phone ? TextDirection.ltr : null,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(
          hintText: phone
              ? '9xxxxxxx'
              : tr(switch (label) {
                  'detail_recipient' => 'review_name',
                  'detail_contents' => 'review_description',
                  _ => label
                }),
          prefixIcon: phone ? const PhonePrefix() : null,
          prefixIconConstraints:
              const BoxConstraints(minWidth: 48, minHeight: 40),
        ),
        inputFormatters: [
          if (phone)
            CheckoutInput.phoneFormatter
          else
            LengthLimitingTextInputFormatter(limit),
        ],
        validator: (value) {
          if (value == null || value.trim().isEmpty) return tr('required');
          if (phone) {
            return CheckoutInput.validPhone(value) ? null : tr('eight_digits');
          }
          return value.runes.length > limit ? tr('checkout_invalid') : null;
        },
        onChanged: onChanged,
      ),
    );
  }
}

class PhonePrefix extends StatelessWidget {
  const PhonePrefix({super.key});
  @override
  Widget build(BuildContext context) => Container(
      width: 48,
      height: 40,
      margin: const EdgeInsetsDirectional.only(end: 8),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
          color: Color(0xfff0f3f8),
          borderRadius:
              BorderRadiusDirectional.horizontal(start: Radius.circular(10))),
      child: const Text('+968',
          textDirection: TextDirection.ltr,
          style: TextStyle(color: Color(0xff697184), fontSize: 13)));
}
