import 'package:flutter/material.dart';
import 'review_style.dart';

import '../../../core/localization/app_locale_controller.dart';

import '../data/cash_checkout.dart';
import '../domain/booking_estimate.dart';
import '../domain/oman_place.dart';

class PickupSummary extends StatelessWidget {
  const PickupSummary(this.loc, this.checkout, this.address,
      {this.edit, super.key});
  final AppLocaleController loc;
  final CashCheckout checkout;
  final String address;
  final Widget? edit;
  @override
  Widget build(BuildContext context) {
    final points = BookingEstimate.fromStops(checkout.stops).points;
    final tr = loc.tr;
    final label = Place.coordinates(address).isEmpty
        ? address
        : tr('area_near', params: {
            'area': Place.nearestName(checkout.from, arabic: loc.isArabic)
          });
    return PickupRows(loc, label, checkout.count, points,
        visits: checkout.pickupCount, edit: edit);
  }
}

String shipmentCount(AppLocaleController loc, int n) => n == 1
    ? loc.tr('review_single')
    : loc.tr('review_count', params: {'n': '$n'});
String reviewAmount(int baisa) =>
    "${baisa ~/ 1000}.${(baisa % 1000).toString().padLeft(3, '0')}";
int stopBaisa(CheckoutPrice price, int i, int count) =>
    int.parse(price.stops[i].shipping.replaceAll('.', '')) * count;

class PickupRows extends StatelessWidget {
  const PickupRows(this.loc, this.address, this.count, this.points,
      {this.edit, this.visits = 1, super.key});
  final int visits;
  final AppLocaleController loc;
  final String address;
  final int count;
  final int? points;
  final Widget? edit;
  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: Tooltip(
                message: tr('checkout_account'),
                child: Text(tr('review_pickup'), style: reviewTitle))),
        if (edit != null) Flexible(child: edit!)
      ]),
      const SizedBox(height: 6),
      ReviewLine(tr('review_address'), address),
      if (points == null)
        ReviewLine(tr('review_reward'), tr('review_no_points'))
      else
        ReviewLine(
            tr('review_reward'), tr('review_points', params: {'n': '$points'}),
            gold: true),
      ReviewLine(
          tr('review_pickup_visit'),
          visits > 1
              ? '$visits'
              : count == 1
                  ? tr('review_visit_one')
                  : tr('review_visit', params: {'n': '$count'}))
    ]);
  }
}

class ReviewCompany extends StatelessWidget {
  const ReviewCompany(this.name, this.count, this.amount, {super.key});
  final String name, count, amount;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Row(children: [
        Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: name.toLowerCase().startsWith('g')
                    ? const Color(0xffdf5929)
                    : const Color(0xff148986),
                borderRadius: BorderRadius.circular(9)),
            child: Text(name.characters.firstOrNull ?? '•',
                style: reviewTitle.copyWith(color: Colors.white))),
        const SizedBox(width: 10),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(name, style: reviewTitle),
              Text(count, style: reviewNote)
            ])),
        Text(amount, style: reviewTitle)
      ]));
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
              Text(loc.tr('split'), style: reviewTitle),
              for (final g in groups.values)
                ReviewCompany(g.company, shipmentCount(loc, g.count),
                    reviewAmount(g.baisa))
            ])));
  }
}
