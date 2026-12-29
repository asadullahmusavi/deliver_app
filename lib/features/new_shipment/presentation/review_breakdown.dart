import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../data/cash_checkout.dart';
import '../domain/booking_estimate.dart';
import '../domain/oman_place.dart';

class PickupSummary extends StatelessWidget {
  const PickupSummary(this.loc, this.checkout, this.address, {super.key});
  final AppLocaleController loc;
  final CashCheckout checkout;
  final String address;
  @override
  Widget build(BuildContext context) {
    final points = BookingEstimate.fromStops(checkout.stops).points;
    final tr = loc.tr;
    final label = Place.coordinates(address).isEmpty
        ? address
        : tr('area_near', params: {
            'area': Place.nearestName(checkout.from, arabic: loc.isArabic)
          });
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('review_pickup'),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(label),
              if (points != null && points > 0)
                Text(tr('review_points', params: {'n': '$points'}),
                    style: const TextStyle(
                        color: Color(0xff906000), fontWeight: FontWeight.bold)),
              Text(tr('review_visit', params: {'n': '${checkout.count}'}))
            ])));
  }
}

class CompanySplit extends StatelessWidget {
  const CompanySplit(this.loc, this.stops, this.price, {super.key});
  final AppLocaleController loc;
  final List<CheckoutStop> stops;
  final CheckoutPrice price;
  @override
  Widget build(BuildContext context) {
    // Group the confirmed parcel prices. The pickup fee and donation apply once.
    final groups = <Object, ({String company, int baisa, int count})>{};
    for (final (i, stop) in stops.indexed) {
      final key = stop.rate.carrierId ?? stop.rate.carrier;
      final previous = groups[key];
      final unit = int.parse(price.stops[i].shipping.replaceAll('.', ''));
      groups[key] = (
        company: stop.rate.carrier,
        count: (previous?.count ?? 0) + stop.count,
        baisa: (previous?.baisa ?? 0) + unit * stop.count
      );
    }
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(loc.tr('split'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              for (final g in groups.values)
                Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(children: [
                      CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(0xff087c78),
                          foregroundColor: Colors.white,
                          child: Text(g.company.characters.firstOrNull ?? '•')),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(g.company,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text(
                                loc.tr('review_count',
                                    params: {'n': '${g.count}'}),
                                style: const TextStyle(
                                    fontSize: 12, color: PortalStyle.muted))
                          ])),
                      Flexible(
                          child: Text(
                              '${g.baisa ~/ 1000}.${(g.baisa % 1000).toString().padLeft(3, '0')} OMR',
                              textDirection: TextDirection.ltr,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)))
                    ]))
            ])));
  }
}
