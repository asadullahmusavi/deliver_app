import 'checkout_stop.dart';

/// A comparison estimate only. Checkout still requests a fresh server price.
class BookingEstimate {
  const BookingEstimate._({this.totalBaisa, this.pickupBaisa, this.points});

  final int? totalBaisa, pickupBaisa, points;

  factory BookingEstimate.fromStops(Iterable<CheckoutStop> stops) {
    int? total, pickup;
    int? points = 0;
    var parcels = 0;
    for (final stop in stops) {
      final rate = stop.rate;
      final price = rate.priceBaisa;
      if (price == null ||
          !rate.canCheckout(pickup: stop.branch != null) ||
          stop.count < 1 ||
          stop.count > 200 - parcels) {
        return const BookingEstimate._();
      }

      if (parcels == 0) {
        total = price;
        pickup = rate.pickupBaisa;
      } else if (total != null &&
          pickup != null &&
          pickup == rate.pickupBaisa) {
        // Each comparison includes pickup. A combined booking pays it once.
        total += price - pickup;
      } else {
        // A legacy quote or a fee change makes the combined price unknown.
        total = null;
        pickup = null;
      }

      final reward = rate.pointsPerShipment;
      points = points == null || reward == null
          ? null
          : points + reward * stop.count;
      parcels += stop.count;
    }
    return BookingEstimate._(
      totalBaisa: total,
      pickupBaisa: pickup,
      points: parcels == 0 ? null : points,
    );
  }
}
