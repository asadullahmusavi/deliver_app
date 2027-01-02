import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../shared/widgets/preview_badge.dart';

const reviewInk = Color(0xff0c173e);
const reviewMuted = Color(0xff697184);
const reviewBorder = Color(0xffe6e8ee);
const reviewBlue =
    LinearGradient(colors: [Color(0xff3988ff), Color(0xff1e59e3)]);
const reviewTitle =
    TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: reviewInk);
const reviewNote = TextStyle(fontSize: 12, color: reviewMuted);
const reviewInset = EdgeInsets.fromLTRB(14, 10, 14, 20);

ThemeData reviewTheme(BuildContext context) {
  final theme = Theme.of(context);
  final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: reviewBorder));
  return theme.copyWith(
    scaffoldBackgroundColor: const Color(0xfff5f6fb),
    cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: const Color(0x260a183d),
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: Color(0xfff0f1f5)),
            borderRadius: BorderRadius.circular(19))),
    inputDecorationTheme: InputDecorationThemeData(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: Color(0xff91939b), fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: Color(0xff3988ff)))),
    switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? const Color(0xff3988ff)
                : const Color(0xffd5dae5))),
  );
}

AppBar reviewBar(AppLocaleController loc,
        {bool preview = false, List<Widget> actions = const []}) =>
    AppBar(
        backgroundColor: Colors.white,
        foregroundColor: reviewInk,
        scrolledUnderElevation: 0,
        toolbarHeight: 58,
        centerTitle: false,
        titleSpacing: 4,
        leadingWidth: 56,
        shape: const Border(bottom: BorderSide(color: reviewBorder)),
        leading: Builder(
            builder: (context) => Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 11, 6, 11),
                child: IconButton.filledTonal(
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => Navigator.maybePop(context),
                    style: IconButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: const Color(0xfff1f4f9),
                        foregroundColor: reviewInk,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11))),
                    icon: const Icon(Icons.chevron_left, size: 19)))),
        title: Text(loc.tr('review'),
            style: const TextStyle(
                color: reviewInk, fontSize: 17, fontWeight: FontWeight.w800)),
        actions: [
          ...actions,
          if (preview)
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: PreviewBadge(loc))
        ]);

class ReviewActions extends StatelessWidget {
  const ReviewActions(this.loc,
      {required this.action, this.busy = false, super.key});
  final AppLocaleController loc;
  final Widget action;
  final bool busy;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (context, box) => Row(children: [
            ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * .40),
                child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: reviewInk,
                        minimumSize: const Size(110, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        side: const BorderSide(color: reviewBorder),
                        elevation: 0,
                        shadowColor: const Color(0x330a183d),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    onPressed: busy ? null : () => Navigator.maybePop(context),
                    child: Text(loc.tr('back_edit'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)))),
            const SizedBox(width: 8),
            Expanded(child: action)
          ]));
}

class ReviewButton extends StatelessWidget {
  const ReviewButton(this.label, {required this.onPressed, super.key});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: BoxDecoration(
          gradient: onPressed == null ? null : reviewBlue,
          borderRadius: BorderRadius.circular(16),
          boxShadow: onPressed == null
              ? null
              : const [
                  BoxShadow(
                      color: Color(0x303988ff),
                      offset: Offset(0, 5),
                      blurRadius: 12)
                ]),
      child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16))),
          child: Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))));
}

class ReviewLine extends StatelessWidget {
  const ReviewLine(this.label, this.value,
      {this.total = false, this.gold = false, super.key});
  final String label, value;
  final bool total, gold;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
          builder: (context, box) => Row(children: [
                Expanded(
                    child: Text(label,
                        style: total
                            ? reviewTitle.copyWith(fontSize: 16)
                            : reviewNote.copyWith(fontSize: 13))),
                const SizedBox(width: 8),
                ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * .66),
                    child: Text(value,
                        textAlign: TextAlign.end,
                        style: total
                            ? reviewTitle.copyWith(fontSize: 16)
                            : TextStyle(
                                fontSize: 13,
                                fontWeight:
                                    gold ? FontWeight.w800 : FontWeight.w400,
                                color: gold
                                    ? const Color(0xffab6500)
                                    : reviewInk)))
              ])));
}

class ReviewDestination extends StatelessWidget {
  const ReviewDestination(this.number, this.address, this.amount, {super.key});
  final int number;
  final String address;
  final String? amount;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                gradient: reviewBlue,
                borderRadius: BorderRadiusDirectional.only(
                    topStart: Radius.circular(12),
                    topEnd: Radius.circular(12),
                    bottomEnd: Radius.circular(12),
                    bottomStart: Radius.circular(4))),
            child: Text('$number',
                style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.bold))),
        const SizedBox(width: 8),
        Expanded(child: Text(address, style: reviewTitle)),
        if (amount != null) ...[
          const SizedBox(width: 8),
          Text(amount!, style: reviewTitle),
          const Text(' OMR', style: reviewNote)
        ]
      ]);
}

class ReviewDonation extends StatelessWidget {
  const ReviewDonation(this.loc, this.value, this.onChanged,
      {this.amount = '0.100', this.unavailable = false, super.key});
  final AppLocaleController loc;
  final bool value, unavailable;
  final ValueChanged<bool>? onChanged;
  final String amount;
  @override
  Widget build(BuildContext context) => Card(
      elevation: 0,
      color: const Color(0xfffffaf1),
      shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xfff8e2bb)),
          borderRadius: BorderRadius.circular(18)),
      child: SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          dense: true,
          value: value,
          onChanged: onChanged,
          secondary: const CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xfffff1db),
              child: Icon(Icons.favorite_border,
                  size: 17, color: Color(0xffeb920b))),
          title: Text(
              amount == '0.100'
                  ? loc.tr('donation')
                  : "${loc.tr('checkout_donation')} · $amount OMR",
              style: reviewTitle),
          subtitle: Text(
              loc.tr(unavailable
                  ? 'review_donation_unavailable'
                  : 'checkout_donation_hint'),
              style: reviewNote.copyWith(fontSize: 11))));
}
