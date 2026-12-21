import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/localization/oman.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/portal_choices.dart';
import 'action_dialog.dart';

Future<void> showMerchantSignup(
    BuildContext context, AppLocaleController loc) async {
  final done = await showDialog<bool>(
      context: context, builder: (_) => MerchantSignup(loc));
  if (context.mounted && done == true) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(loc.tr('merchant_done'))));
  }
}

class MerchantSignup extends StatefulWidget {
  const MerchantSignup(this.loc, {super.key});
  final AppLocaleController loc;
  @override
  State<MerchantSignup> createState() => _MerchantSignupState();
}

class _MerchantSignupState extends State<MerchantSignup> {
  final form = GlobalKey<FormState>();
  String region = governorates.first;
  static const groups = {
    'channel': [
      'social',
      'online_store',
      'home_seller',
      'shop',
      'other_channel'
    ],
    'monthly': ['1–20', '21–100', '101+'],
    'callback': ['morning', 'afternoon', 'evening']
  };
  final selections = {
    for (final entry in groups.entries) entry.key: entry.value.first
  };

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return ActionDialog(widget.loc,
        title: 'merchant_title',
        icon: Icons.storefront_outlined,
        action: 'submit', submit: () {
      // The demo validates input locally and never persists personal details.
      if (form.currentState!.validate()) Navigator.pop(context, true);
    },
        content: Form(
            key: form,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final key in [
                      'free_signup',
                      'no_registration',
                      'no_fees'
                    ])
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                              color: PortalStyle.mist,
                              borderRadius: BorderRadius.circular(14)),
                          child: Text(tr(key),
                              style: const TextStyle(
                                  color: Color(0xFF204FA4),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12)))
                  ]),
                  const SizedBox(height: 12),
                  Text(tr('merchant_help'),
                      style: const TextStyle(color: PortalStyle.muted)),
                  const SizedBox(height: 16),
                  TextFormField(
                      decoration: InputDecoration(
                          labelText: tr('store_name'),
                          prefixIcon: const Icon(Icons.person_outline)),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? tr('required') : null),
                  const SizedBox(height: 14),
                  TextFormField(
                      decoration: InputDecoration(
                          labelText: tr('phone'),
                          prefixIcon: const Center(
                              widthFactor: 1.6,
                              child: Text('+968',
                                  textDirection: TextDirection.ltr))),
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8)
                      ],
                      validator: (v) =>
                          v?.length == 8 ? null : tr('eight_digits')),
                  const SizedBox(height: 14),
                  PortalSelect(governorates, region,
                      (s) => setState(() => region = s), tr,
                      caption: tr('governorate')),
                  for (final entry in groups.entries) ...[
                    const SizedBox(height: 12),
                    Text(tr(entry.key),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    PortalChoices(entry.value, selections[entry.key]!,
                        (s) => setState(() => selections[entry.key] = s), tr)
                  ]
                ])));
  }
}
