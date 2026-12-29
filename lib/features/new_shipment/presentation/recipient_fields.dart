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
    super.key,
  });

  final AppLocaleController loc;
  final RecipientDraft draft;
  final int index;
  final bool enabled, last;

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
              enabled: enabled,
            );
            final phone = CheckoutContactField(
              loc,
              'checkout_recipient_phone',
              draft.phone,
              (v) => draft.phone = v,
              index: index,
              enabled: enabled,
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
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        key: ValueKey(index == 0 ? label : '$label-$index'),
        initialValue: value,
        enabled: enabled,
        keyboardType: phone ? TextInputType.phone : TextInputType.text,
        textDirection: phone ? TextDirection.ltr : null,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(
          labelText: tr(label),
          prefixText: phone ? '+968 ' : null,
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
