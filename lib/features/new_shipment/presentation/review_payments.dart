import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../../engagement/presentation/merchant_access.dart';
import 'review_style.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../engagement/presentation/merchant_signup.dart';

Future<void> explainCod(BuildContext context, AppLocaleController loc,
    {bool preview = false}) async {
  final tr = loc.tr;
  final apply = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x880c1e43),
      builder: (context) {
        final access = MerchantScope.maybeOf(context)?.access;
        if (access != null) {
          return AlertDialog(
            scrollable: true,
            title: Text(tr('cod')),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tr(access == MerchantAccess.approved
                    ? 'merchant_rate_unavailable'
                    : 'cod_intro')),
                const SizedBox(height: 12),
                MerchantBadge(loc, access),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(tr('close'))),
              if (access.editable)
                FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(tr(access == MerchantAccess.pending
                        ? 'merchant_edit'
                        : access == MerchantAccess.rejected
                            ? 'merchant_reapply'
                            : 'merchant_create'))),
              if (access == MerchantAccess.unavailable)
                TextButton(
                    onPressed: MerchantScope.maybeOf(context)?.refresh,
                    child: Text(tr('wallet_retry'))),
            ],
          );
        }
        return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Dialog(
                backgroundColor: Colors.white,
                insetPadding: const EdgeInsets.all(12),
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                      gradient: PortalStyle.navy,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 3),
                                            decoration: BoxDecoration(
                                                color: PortalStyle.gold,
                                                borderRadius:
                                                    BorderRadius.circular(16)),
                                            child: Text(tr('cod_merchants'),
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        const SizedBox(height: 8),
                                        Text(tr('cod'),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 18,
                                                color: Colors.white)),
                                        Text(tr('cod_intro'),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13))
                                      ])),
                              const SizedBox(height: 12),
                              LayoutBuilder(
                                  builder: (context, box) => Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            for (final (icon, key) in const [
                                              (Icons.bolt, 'cod_free'),
                                              (Icons.person_outline, 'cod_cr'),
                                              (
                                                Icons.wallet_outlined,
                                                'cod_wallet'
                                              ),
                                              (Icons.schedule, 'cod_activate')
                                            ])
                                              Container(
                                                  width: box.maxWidth < 290
                                                      ? box.maxWidth
                                                      : (box.maxWidth - 8) / 2,
                                                  padding:
                                                      const EdgeInsets.all(10),
                                                  decoration: BoxDecoration(
                                                      color: PortalStyle.mist,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16)),
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        CircleAvatar(
                                                            radius: 15,
                                                            backgroundColor:
                                                                Colors.white,
                                                            child: Icon(icon,
                                                                size: 16,
                                                                color:
                                                                    PortalStyle
                                                                        .blue)),
                                                        const SizedBox(
                                                            height: 5),
                                                        Text(tr(key),
                                                            style: const TextStyle(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800)),
                                                        Text(tr('${key}_info'),
                                                            style: const TextStyle(
                                                                fontSize: 12,
                                                                color:
                                                                    PortalStyle
                                                                        .muted))
                                                      ]))
                                          ])),
                              const SizedBox(height: 12),
                              Row(children: [
                                Expanded(
                                    child: OutlinedButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: Text(tr('cod_skip'),
                                            textAlign: TextAlign.center))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: FilledButton(
                                        style: FilledButton.styleFrom(
                                            backgroundColor: PortalStyle.ink),
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: Text(tr('cod_apply'),
                                            textAlign: TextAlign.center)))
                              ])
                            ])))));
      });
  if (apply == true && context.mounted) {
    await showMerchantSignup(context, loc,
        previewOnly: preview && MerchantScope.maybeOf(context)?.access == null);
  }
}

/// Shipping payment is separate from collection of a merchant's goods.
class ReviewPayments extends StatefulWidget {
  const ReviewPayments(this.loc,
      {this.preview = false,
      this.credit,
      this.onRefresh,
      this.covered = false,
      this.selectedCredit = false,
      this.onCredit,
      super.key});
  final AppLocaleController loc;
  final bool preview, covered, selectedCredit;
  final String? credit;
  final Future<void> Function()? onRefresh;
  final ValueChanged<bool>? onCredit;
  @override
  State<ReviewPayments> createState() => _ReviewPaymentsState();
}

class _ReviewPaymentsState extends State<ReviewPayments> {
  late bool online = widget.preview;
  bool previewCredit = false;

  Future<void> _chooseCredit() async {
    if (widget.preview) {
      setState(() {
        online = false;
        previewCredit = true;
      });
      return;
    }
    if (!widget.covered) {
      await widget.onRefresh?.call();
      return;
    }
    widget.onCredit?.call(true);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final access = MerchantScope.maybeOf(context)?.access;
    Widget method(IconData icon, String title, String detail, List<String> tags,
            {bool selected = false, VoidCallback? action}) =>
        Semantics(
            selected: selected,
            button: true,
            enabled: action != null,
            child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        side: BorderSide(
                            color:
                                selected ? PortalStyle.blue : PortalStyle.line),
                        borderRadius: BorderRadius.circular(16)),
                    child: InkWell(
                        onTap: action,
                        borderRadius: BorderRadius.circular(16),
                        child: Ink(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: selected
                                    ? const LinearGradient(colors: [
                                        Color(0xfff2f7ff),
                                        Colors.white
                                      ])
                                    : null),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 9),
                            child: Row(children: [
                              Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                      color: selected
                                          ? PortalStyle.blue
                                          : PortalStyle.mist,
                                      borderRadius: BorderRadius.circular(12)),
                                  child: Icon(icon,
                                      color: selected
                                          ? Colors.white
                                          : PortalStyle.muted,
                                      size: 19)),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(tr(title),
                                        style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: action == null
                                                ? PortalStyle.muted
                                                : PortalStyle.ink)),
                                    Text(tr(detail),
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: PortalStyle.muted)),
                                    const SizedBox(height: 4),
                                    Wrap(spacing: 4, runSpacing: 4, children: [
                                      for (final tag in tags)
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 3, vertical: 2),
                                            decoration: BoxDecoration(
                                                color: PortalStyle.mist,
                                                borderRadius:
                                                    BorderRadius.circular(6)),
                                            child: Text(tag,
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.w700))),
                                      if (title == 'credit' &&
                                          !widget.preview &&
                                          (access == null || access.canApply) &&
                                          widget.credit == null)
                                        InkWell(
                                            onTap: () => showMerchantSignup(
                                                context, widget.loc),
                                            child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 5,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xfffff6e5),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6)),
                                                child: Text(tr(access == MerchantAccess.rejected ? 'merchant_reapply' : 'merchant_title'),
                                                    style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            Color(0xff955e10)))))
                                    ])
                                  ])),
                              Icon(
                                  selected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  color: selected
                                      ? PortalStyle.blue
                                      : PortalStyle.line,
                                  size: 18)
                            ]))))));
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    const Icon(Icons.credit_card_outlined, size: 15),
                    const SizedBox(width: 6),
                    Expanded(child: Text(tr('pay_method'), style: reviewTitle))
                  ]),
                  method(
                      Icons.credit_card_outlined,
                      'pay_online',
                      widget.preview ? 'pay_before' : 'pay_unavailable',
                      ['Visa', 'Mastercard', 'Apple Pay', tr('pay_bank')],
                      selected: online,
                      action: widget.preview
                          ? () => setState(() => online = true)
                          : null),
                  method(Icons.payments_outlined, 'cash', 'pay_cash_hint',
                      [tr('pay_recipient'), tr('pay_courier')],
                      selected: !online &&
                          !(widget.preview
                              ? previewCredit
                              : widget.selectedCredit), action: () {
                    widget.onCredit?.call(false);
                    setState(() {
                      online = false;
                      previewCredit = false;
                    });
                  }),
                  method(
                      Icons.account_balance_wallet_outlined,
                      'credit',
                      widget.preview
                          ? 'credit_preview'
                          : widget.credit == null
                              ? 'pay_credit_hint'
                              : widget.covered
                                  ? 'credit_charge'
                                  : 'credit_short',
                      [
                        if (widget.credit != null) '${widget.credit} OMR',
                        if (!widget.preview && !widget.covered)
                          tr('credit_refresh'),
                      ],
                      selected: widget.preview
                          ? previewCredit && !online
                          : widget.selectedCredit,
                      action: _chooseCredit),
                ])));
  }
}
