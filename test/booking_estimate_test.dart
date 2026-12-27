import 'package:delivery_portal/features/new_shipment/domain/booking_estimate.dart';
import 'package:delivery_portal/features/new_shipment/domain/carrier_quote.dart';
import 'package:delivery_portal/features/new_shipment/domain/checkout_stop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

CheckoutStop _stop(Object price,
    {Object? fee, Object? points, int count = 1, int? carrierId = 7}) {
  return CheckoutStop(
    rate: CarrierQuote.fromJson({
      'carrier': 'Courier',
      'carrier_id': carrierId,
      'service': 'standard',
      'price_omr': price,
      'eta_hours': 24,
      if (fee != null) 'pickup_fee_omr': fee,
      if (points != null) 'points_per_shipment': points,
    }),
    to: const LatLng(23.61, 58.48),
    count: count,
    branch: null,
  );
}

void main() {
  test('One stop already includes its pickup and all parcels', () {
    final stop = _stop('4.001', fee: '0.500', count: 3, points: 10);
    expect(stop.rate.priceOmr, 4.001);
    final estimate = BookingEstimate.fromStops([stop]);
    expect(estimate.totalBaisa, 4001);
    expect(estimate.pickupBaisa, 500);
    expect(estimate.points, 30);
  });

  test('Multiple couriers share one pickup and earn points per parcel', () {
    final estimate = BookingEstimate.fromStops([
      _stop('2.501', fee: '0.500', points: 10, count: 2),
      _stop('4.750', fee: '0.500', points: 10, count: 5, carrierId: 8),
      _stop('1.501', fee: '0.500', points: 6),
    ]);
    expect(estimate.totalBaisa, 7752);
    expect(estimate.pickupBaisa, 500);
    expect(estimate.points, 76);
  });

  test('A free pickup and zero points are different from missing values', () {
    final estimate = BookingEstimate.fromStops([
      _stop(1.001, fee: 0, points: 0),
      _stop('0.1', fee: '0.000', points: 0),
    ]);
    expect(estimate.totalBaisa, 1101);
    expect(estimate.pickupBaisa, 0);
    expect(estimate.points, 0);
  });

  test('A legacy quote is only enough to price its own stop', () {
    final legacy = _stop('3.500', count: 2);
    final single = BookingEstimate.fromStops([legacy]);
    expect(single.totalBaisa, 3500);
    expect(single.pickupBaisa, isNull);
    expect(single.points, isNull);
    final current = _stop('2.500', fee: '0.500', points: 10);
    for (final stops in [
      [legacy, legacy],
      [legacy, current],
      [current, legacy, current],
    ]) {
      final estimate = BookingEstimate.fromStops(stops);
      expect(estimate.totalBaisa, isNull);
      expect(estimate.pickupBaisa, isNull);
      expect(estimate.points, isNull);
    }
  });

  test('Different pickup fees hide the price without hiding known rewards', () {
    final estimate = BookingEstimate.fromStops([
      _stop('2.501', fee: '0.500', points: 10),
      _stop('4.750', fee: '0.750', points: 10),
    ]);
    expect(estimate.totalBaisa, isNull);
    expect(estimate.pickupBaisa, isNull);
    expect(estimate.points, 20);
  });

  test('Invalid rewards never become a partial points balance', () {
    for (final points in [-1, 1.5, 'unknown', 0x100000000]) {
      final estimate = BookingEstimate.fromStops([
        _stop('2.000', fee: '0.500', points: 10),
        _stop('2.500', fee: '0.500', points: points),
      ]);
      expect(estimate.totalBaisa, 4000);
      expect(estimate.points, isNull);
    }
  });

  test('No rounding, negative values or impossible pickup fees', () {
    for (final amount in ['-1.000', 'invalid', 'NaN', 'Infinity']) {
      expect(() => _stop(amount), throwsFormatException);
    }
    for (final stop in [
      _stop('1.0011'),
      _stop('1e3'),
      _stop('9999999999999999'),
      _stop('1.000', fee: '0.0001'),
      _stop('1.000', fee: '-0.100'),
      _stop('1.000', fee: '1.001'),
    ]) {
      final estimate = BookingEstimate.fromStops([stop]);
      expect(estimate.totalBaisa, isNull);
      expect(estimate.pickupBaisa, isNull);
    }
  });

  test('Never estimate an empty, partial, invalid or sample booking', () {
    const sample = CheckoutStop(
      rate: CarrierQuote('Sample', 2, 24, carrierId: 7, service: 'standard'),
      to: LatLng(23.61, 58.48),
      count: 1,
      branch: null,
    );
    final valid = _stop('2.500', fee: '0.500', points: 10);
    for (final stops in [
      <CheckoutStop>[],
      [sample],
      [valid, sample],
      [_stop('1.000', carrierId: null)],
      [_stop('1.000', count: 0)],
      [valid, _stop('2.000', fee: '0.500', count: 100)],
    ]) {
      final estimate = BookingEstimate.fromStops(stops);
      expect(estimate.totalBaisa, isNull);
      expect(estimate.pickupBaisa, isNull);
      expect(estimate.points, isNull);
    }
  });
}
