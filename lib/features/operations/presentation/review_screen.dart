import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../data/booking_review.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen(
      {super.key,
      required this.client,
      required this.loc,
      required this.booking});

  final ApiClient client;
  final AppLocaleController loc;
  final PendingBooking booking;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _Location {
  _Location(ReviewParcel order, int index)
      : pickup = index > 0 && order.pickupIndex == index
            ? TextEditingController(text: order.pickupCity)
            : null,
        city = TextEditingController(text: order.city),
        area = TextEditingController(text: order.area);

  final TextEditingController city, area;
  final TextEditingController? pickup;

  void dispose() {
    pickup?.dispose();
    city.dispose();
    area.dispose();
  }

  Map<String, String> toJson() => {
        'city': city.text.trim(),
        'area': area.text.trim(),
        if (pickup case final controller?) 'pickup_city': controller.text.trim(),
      };
}

class _ReviewScreenState extends State<ReviewScreen> {
  final form = GlobalKey<FormState>();
  late final pickup = TextEditingController(text: widget.booking.pickupCity);
  late final destinations = [
    for (final (i, order) in widget.booking.orders.indexed) _Location(order, i)
  ];
  bool submitting = false;
  bool completed = false;
  String? error;

  @override
  void dispose() {
    pickup.dispose();
    for (final place in destinations) {
      place.dispose();
    }
    super.dispose();
  }

  Future<void> decide(bool approve) async {
    if (submitting) return;
    FocusScope.of(context).unfocus();
    if (approve && !form.currentState!.validate()) return;
    final tr = widget.loc.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(tr(approve ? 'ops_confirm_approve' : 'ops_confirm_reject')),
        content:
            Text(tr(approve ? 'ops_approval_detail' : 'ops_rejection_detail')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr('ops_back'))),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr(approve ? 'ops_approve' : 'ops_reject'))),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      submitting = true;
      error = null;
    });
    List<String> numbers;
    try {
      numbers = await widget.booking.decide(widget.client,
          approve: approve,
          pickupCity: pickup.text.trim(),
          destinations: [for (final place in destinations) place.toJson()]);
    } catch (e) {
      if (!mounted) return;
      final code = e is AppException ? e.statusCode : null;
      setState(() {
        submitting = false;
        error = switch (code) {
          403 => 'ops_forbidden',
          404 || 409 => 'ops_stale',
          422 => 'ops_invalid',
          _ => 'ops_unknown',
        };
      });
      return;
    }
    if (!mounted) return;
    setState(() => completed = true);
    await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
              scrollable: true,
              title: Text(tr(approve ? 'ops_created' : 'ops_rejected')),
              content: approve
                  ? SelectableText(numbers.join('\n'),
                      textDirection: TextDirection.ltr)
                  : null,
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(tr('close')))
              ],
            ));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final booking = widget.booking;
    final mustRefresh = error != null && error != 'ops_invalid';
    return PopScope(
      canPop: !submitting && !mustRefresh,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !submitting && mustRefresh) Navigator.pop(context, true);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(tr('ops_review'))),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
              key: form,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('${booking.total} OMR',
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.headlineSmall),
                      Text(tr('booking_id')),
                      SelectableText(booking.id,
                          textDirection: TextDirection.ltr),
                      const Divider(height: 28),
                      Text(tr('pickup_address'),
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(booking.origin),
                      if (booking.canApprove)
                        _field(pickup, 'ops_pickup')
                      else
                        Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(tr(switch (booking.block) {
                              'reprice' => 'ops_reprice',
                              'inactive' || 'invalid' => 'ops_invalid_terms',
                              _ => 'ops_blocked',
                            }))),
                      for (final (index, parcel) in booking.orders.indexed)
                        _parcel(index, parcel),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Semantics(
                              liveRegion: true,
                              child: Text(tr(error!),
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error))),
                        ),
                      if (submitting)
                        LinearProgressIndicator(value: completed ? 1 : null)
                      else if (mustRefresh)
                        FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(tr('ops_refresh')))
                      else
                        Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 12,
                            children: [
                              OutlinedButton(
                                  onPressed: () => decide(false),
                                  child: Text(tr('ops_reject'))),
                              if (booking.canApprove)
                                FilledButton(
                                    onPressed: () => decide(true),
                                    child: Text(tr('ops_approve'))),
                            ]),
                    ]),
              )),
        ))),
      ),
    );
  }

  Widget _field(TextEditingController controller, String key) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextFormField(
          controller: controller,
          enabled: !submitting,
          textInputAction: TextInputAction.next,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(labelText: widget.loc.tr(key)),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty || text.runes.length > 64) {
              return widget.loc.tr('ops_required');
            }
            return null;
          },
        ),
      );

  Widget _parcel(int index, ReviewParcel parcel) {
    final tr = widget.loc.tr;
    final booking = widget.booking;
    final target = destinations[index];
    final sameAddress = index > 0 &&
        parcel.destination.trim() == booking.orders.first.destination.trim();
    return Card(
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(
                tr('ops_parcel', params: {
                  'n': '${index + 1}',
                  'total': '${booking.orders.length}'
                }),
                style: const TextStyle(
                    color: PortalStyle.blue, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (parcel.pickupIndex > 0 && parcel.origin != null) ...[
              Text("${tr('pickup_address')} · ${parcel.origin}"),
              if (booking.canApprove && target.pickup != null)
                _field(target.pickup!, 'ops_pickup'),
            ],
            Text(parcel.destination,
                style: Theme.of(context).textTheme.titleMedium),
            Text(
                "${parcel.carrier} · ${tr(parcel.service == 'vip' ? 'quote_vip' : 'quote_standard')}"),
            Text(parcel.branch ?? tr('home_delivery')),
            Text("${tr('detail_contents')} · ${parcel.contents}"),
            if (parcel.cod case final amount?)
              Text("${tr('service_cod')} · $amount OMR"),
            if (booking.canApprove) ...[
              if (sameAddress)
                TextButton.icon(
                    icon: const Icon(Icons.content_copy, size: 18),
                    label: Text(tr('ops_copy')),
                    onPressed: submitting
                        ? null
                        : () {
                            target.city.text = destinations.first.city.text;
                            target.area.text = destinations.first.area.text;
                          }),
              _field(target.city, 'ops_city'),
              _field(target.area, 'ops_area'),
            ],
          ]),
        ));
  }
}
