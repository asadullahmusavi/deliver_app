import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../data/cash_checkout.dart';
import '../domain/checkout_draft.dart';
import 'recipient_fields.dart';
import 'review_style.dart';

/// Mount only the visible page. All rows have already passed workbook
/// validation, and edits are committed only after the form validates.
class BulkReview extends StatefulWidget {
  const BulkReview(this.loc, this.checkout, this.contacts,
      {required this.enabled, super.key});

  final AppLocaleController loc;
  final CashCheckout checkout;
  final List<RecipientDraft> contacts;
  final bool enabled;

  @override
  State<BulkReview> createState() => _BulkReviewState();
}

class _BulkReviewState extends State<BulkReview> {
  static const _size = 5;
  int page = 0;
  String search = '';
  final top = GlobalKey();
  String t(String en, String ar) => widget.loc.isArabic ? ar : en;

  Future<void> edit(int index) async {
    final current = widget.contacts[index];
    final draft = RecipientDraft()
      ..name = current.name
      ..phone = current.phone
      ..contents = current.contents;
    final form = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${widget.loc.tr('order_prefix')} ${index + 1}'),
        scrollable: true,
        content: Form(
            key: form,
            child: SizedBox(
                width: 420, child: RecipientFields(widget.loc, draft))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(widget.loc.tr('close'))),
          FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: Text(widget.loc.tr('confirm'))),
        ],
      ),
    );
    if (!mounted || !widget.enabled || saved != true) return;
    setState(() {
      current.name = draft.name.trim();
      current.phone = draft.phone.trim();
      current.contents = draft.contents.trim();
      search = '';
      page = index ~/ _size;
      _query.clear();
    });
  }

  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void go(int next) {
    FocusScope.of(context).unfocus();
    setState(() => page = next);
    Scrollable.ensureVisible(top.currentContext!,
        duration: const Duration(milliseconds: 200));
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.contacts.indexed.where((item) {
      final (i, c) = item;
      return search.isEmpty ||
          '${c.name} ${c.phone} ${widget.checkout.stops[i].address} ${c.contents}'
              .toLowerCase()
              .contains(search);
    }).toList();
    return Column(
        key: top,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.contacts.length > _size) ...[
            TextField(
                controller: _query,
                decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: t('Find a recipient, phone or address',
                        'البحث بالاسم أو الهاتف أو العنوان')),
                onChanged: (value) => setState(() {
                      search = value.trim().toLowerCase();
                      page = 0;
                    })),
            const SizedBox(height: 6),
            Text(
                t('Showing ${rows.length} of ${widget.contacts.length} orders. Confirmation includes all orders.',
                    'تم العثور على ${rows.length} من ${widget.contacts.length} طلب. يشمل التأكيد جميع الطلبات.'),
                style: reviewNote),
          ],
          for (final (i, c) in rows.skip(page * _size).take(_size))
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Expanded(
                              child: Text('${i + 1}. ${c.name}',
                                  style: reviewTitle)),
                          if (widget.checkout.price case final price?)
                            Text('${price.stops[i].shipping} OMR',
                                style: reviewTitle),
                          IconButton(
                              tooltip: widget.loc.tr('review_edit'),
                              onPressed: widget.enabled ? () => edit(i) : null,
                              icon: const Icon(Icons.edit_outlined, size: 19)),
                        ]),
                        Text('+968 ${c.phone}',
                            textDirection: TextDirection.ltr),
                        if (widget.checkout.multiplePickups)
                          Text(
                              '${widget.loc.tr('pickup_address')} · ${widget.checkout.pickupAt(i).name}',
                              style: reviewNote),
                        Text(widget.checkout.stops[i].address),
                        Text(c.contents),
                        if (c.cod)
                          Text('${widget.loc.tr('cod')} · ${c.goods} OMR',
                              style: reviewTitle),
                        const Divider(),
                        Text(
                            [
                              widget.checkout.stops[i].rate.carrier,
                              widget.loc.tr(
                                  'quote_${widget.checkout.stops[i].rate.service}'),
                              widget.checkout.stops[i].branch ??
                                  widget.loc.tr('home_delivery'),
                              '${widget.checkout.price?.stops[i].hours ?? widget.checkout.stops[i].rate.hours} ${widget.loc.tr('hours')}',
                            ].join(' · '),
                            style: reviewNote),
                      ],
                    ))),
          if (rows.length > _size)
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(
                  onPressed: page == 0 ? null : () => go(page - 1),
                  icon: const Icon(Icons.chevron_left)),
              Text('${page + 1} / ${(rows.length / _size).ceil()}',
                  textDirection: TextDirection.ltr),
              IconButton(
                  onPressed: (page + 1) * _size >= rows.length
                      ? null
                      : () => go(page + 1),
                  icon: const Icon(Icons.chevron_right)),
            ]),
        ]);
  }
}
